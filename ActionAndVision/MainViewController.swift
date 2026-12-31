//
//  MainViewController.swift
//  Freekick
//
//  Setup Instructions screen, shown when the user taps Start in developer mode or
//  from a fresh install with no recordings. Visual language matches the rest of the
//  app: background image + gradient overlay, Inter type, translucent primary button.
//

import UIKit
import AVFoundation

class MainViewController: UIViewController {

    private let gifImageView = UIImageView()
    private let playButton = UIButton(type: .system)

    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = .black
        // Storyboard scene is intentionally bare (see Main.storyboard), but hide anything
        // that might linger to be safe.
        view.subviews.forEach { $0.isHidden = true }
        setupBackground()
        setupContent()
    }

    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        // Setup screen keeps the nav bar visible for the back arrow.
        navigationController?.setNavigationBarHidden(false, animated: animated)
    }

    private func setupBackground() {
        let background = UIImageView(image: UIImage(named: "appbackground"))
        background.translatesAutoresizingMaskIntoConstraints = false
        background.contentMode = .scaleAspectFill
        background.clipsToBounds = true
        view.addSubview(background)

        let overlay = SetupGradientOverlay()
        overlay.translatesAutoresizingMaskIntoConstraints = false
        overlay.topColor = UIColor.black.withAlphaComponent(0.70)
        overlay.bottomColor = UIColor.black.withAlphaComponent(0.55)
        view.addSubview(overlay)

        NSLayoutConstraint.activate([
            background.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            background.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            background.topAnchor.constraint(equalTo: view.topAnchor),
            background.bottomAnchor.constraint(equalTo: view.bottomAnchor),
            overlay.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            overlay.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            overlay.topAnchor.constraint(equalTo: view.topAnchor),
            overlay.bottomAnchor.constraint(equalTo: view.bottomAnchor)
        ])
    }

    private func setupContent() {
        let titleLabel = UILabel()
        titleLabel.translatesAutoresizingMaskIntoConstraints = false
        titleLabel.text = "Setup"
        titleLabel.font = UIFont(name: "Inter-ExtraBold", size: 30) ?? UIFont.systemFont(ofSize: 30, weight: .heavy)
        titleLabel.textColor = .white
        titleLabel.textAlignment = .center

        gifImageView.translatesAutoresizingMaskIntoConstraints = false
        gifImageView.contentMode = .scaleAspectFit
        gifImageView.clipsToBounds = true
        gifImageView.layer.cornerRadius = 12
        gifImageView.backgroundColor = UIColor.white.withAlphaComponent(0.05)
        gifImageView.loadGif(name: "freekickExample")

        let stepsStack = UIStackView()
        stepsStack.translatesAutoresizingMaskIntoConstraints = false
        stepsStack.axis = .vertical
        stepsStack.spacing = 20
        stepsStack.alignment = .fill
        stepsStack.addArrangedSubview(makeStepRow(number: 1, text: "Stabilize your phone on the ground or on a tripod"))
        stepsStack.addArrangedSubview(makeStepRow(number: 2, text: "Position the goal on one side of the screen"))
        stepsStack.addArrangedSubview(makeStepRow(number: 3, text: "Kick from the other side (8 shots max)"))

        let footerLabel = UILabel()
        footerLabel.translatesAutoresizingMaskIntoConstraints = false
        footerLabel.text = "Double tap the screen to end your session"
        footerLabel.font = UIFont.italicSystemFont(ofSize: 14)
        footerLabel.textColor = UIColor.white.withAlphaComponent(0.65)
        footerLabel.textAlignment = .center
        footerLabel.numberOfLines = 0

        configurePlayButton()

        let items: [UIView] = [titleLabel, gifImageView, stepsStack, footerLabel, playButton]
        items.forEach { view.addSubview($0) }

        // Vertical rhythm. Every gap is a multiple of one spacing unit, and the unit grows with
        // the screen, so the content fills the safe area instead of floating in the middle with
        // empty bands above and below. The multiples group things that belong together:
        //   title ─ GIF               tight (header block)
        //   GIF ─ steps               widest break (demo → instructions)
        //   steps ─ footer            medium (footer is part of the instructions)
        //   footer ─ Play             medium-wide (separates the call to action)
        // Outer margins match the unit, and absorb any leftover space once the unit hits its cap
        // on very tall phones, so the gaps never stretch to look disconnected.
        let safe = view.safeAreaLayoutGuide
        let unit = UILayoutGuide()
        let topMargin = UILayoutGuide()
        let bottomMargin = UILayoutGuide()
        [unit, topMargin, bottomMargin].forEach { view.addLayoutGuide($0) }

        let gapMultiples: [CGFloat] = [0.7, 1.4, 0.9, 1.1]   // between consecutive items
        var constraints: [NSLayoutConstraint] = []
        for (i, multiple) in gapMultiples.enumerated() {
            let gap = UILayoutGuide()
            view.addLayoutGuide(gap)
            constraints += [
                gap.topAnchor.constraint(equalTo: items[i].bottomAnchor),
                gap.bottomAnchor.constraint(equalTo: items[i + 1].topAnchor),
                gap.heightAnchor.constraint(equalTo: unit.heightAnchor, multiplier: multiple)
            ]
        }

        // Unit tracks the outer margins (so top/bottom space reads like the other gaps), capped so
        // tall phones don't get airy, floored so small phones keep some separation.
        let unitMatchesMargin = unit.heightAnchor.constraint(equalTo: topMargin.heightAnchor)
        unitMatchesMargin.priority = .defaultHigh

        // Preferred GIF width; it gives way (shrinking the GIF) only if a short phone can't fit
        // everything at the minimum spacing.
        let gifWidth = gifImageView.widthAnchor.constraint(equalTo: view.widthAnchor, multiplier: 0.9)
        gifWidth.priority = UILayoutPriority(700)

        constraints += [
            topMargin.topAnchor.constraint(equalTo: safe.topAnchor),
            topMargin.bottomAnchor.constraint(equalTo: titleLabel.topAnchor),
            bottomMargin.topAnchor.constraint(equalTo: playButton.bottomAnchor),
            bottomMargin.bottomAnchor.constraint(equalTo: safe.bottomAnchor),
            bottomMargin.heightAnchor.constraint(equalTo: topMargin.heightAnchor),
            topMargin.heightAnchor.constraint(greaterThanOrEqualTo: unit.heightAnchor),

            unit.heightAnchor.constraint(lessThanOrEqualToConstant: 40),
            unit.heightAnchor.constraint(greaterThanOrEqualToConstant: 10),
            unitMatchesMargin,

            titleLabel.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            gifImageView.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            stepsStack.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            footerLabel.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            playButton.centerXAnchor.constraint(equalTo: view.centerXAnchor),

            gifWidth,
            gifImageView.widthAnchor.constraint(lessThanOrEqualTo: view.widthAnchor, multiplier: 0.9),
            gifImageView.heightAnchor.constraint(equalTo: gifImageView.widthAnchor, multiplier: 9.0 / 16.0),

            // Steps and footer share one reading width so the rows line up under the GIF.
            stepsStack.widthAnchor.constraint(equalTo: view.widthAnchor, constant: -64),
            footerLabel.widthAnchor.constraint(equalTo: stepsStack.widthAnchor),

            playButton.widthAnchor.constraint(equalToConstant: 260),
            playButton.heightAnchor.constraint(equalToConstant: 60)
        ]
        NSLayoutConstraint.activate(constraints)
    }

    private func makeStepRow(number: Int, text: String) -> UIView {
        let container = UIView()
        container.translatesAutoresizingMaskIntoConstraints = false

        let numberLabel = UILabel()
        numberLabel.translatesAutoresizingMaskIntoConstraints = false
        numberLabel.text = "\(number)."
        numberLabel.font = UIFont(name: "Inter-Bold", size: 20) ?? UIFont.systemFont(ofSize: 20, weight: .bold)
        numberLabel.textColor = HowItWorksViewController.accentGreen
        numberLabel.setContentHuggingPriority(.required, for: .horizontal)
        numberLabel.setContentCompressionResistancePriority(.required, for: .horizontal)
        container.addSubview(numberLabel)

        let textLabel = UILabel()
        textLabel.translatesAutoresizingMaskIntoConstraints = false
        textLabel.text = text
        textLabel.font = UIFont(name: "Inter-Regular", size: 17) ?? UIFont.systemFont(ofSize: 17, weight: .regular)
        textLabel.textColor = UIColor.white.withAlphaComponent(0.92)
        textLabel.numberOfLines = 0
        container.addSubview(textLabel)

        NSLayoutConstraint.activate([
            numberLabel.leadingAnchor.constraint(equalTo: container.leadingAnchor),
            numberLabel.topAnchor.constraint(equalTo: container.topAnchor),

            textLabel.leadingAnchor.constraint(equalTo: numberLabel.trailingAnchor, constant: 10),
            textLabel.trailingAnchor.constraint(equalTo: container.trailingAnchor),
            textLabel.topAnchor.constraint(equalTo: container.topAnchor),
            textLabel.bottomAnchor.constraint(equalTo: container.bottomAnchor)
        ])
        return container
    }

    private func configurePlayButton() {
        playButton.translatesAutoresizingMaskIntoConstraints = false
        playButton.setTitle("Play", for: .normal)
        playButton.setTitleColor(.white, for: .normal)
        playButton.titleLabel?.font = UIFont.systemFont(ofSize: 19, weight: .bold)
        playButton.backgroundColor = UIColor.white.withAlphaComponent(0.42)
        playButton.layer.cornerRadius = 30
        playButton.layer.borderColor = UIColor.white.withAlphaComponent(0.20).cgColor
        playButton.layer.borderWidth = 1
        playButton.layer.shadowColor = UIColor.black.cgColor
        playButton.layer.shadowRadius = 10
        playButton.layer.shadowOpacity = 0.25
        playButton.layer.shadowOffset = CGSize(width: 0, height: 4)
        playButton.addTarget(self, action: #selector(playTapped), for: .touchUpInside)
    }

    @objc private func playTapped() {
        guard let sp = storyboard?.instantiateViewController(withIdentifier: "SourcePickerViewController") else { return }
        navigationController?.pushViewController(sp, animated: true)
    }
}

// MARK: - SetupGradientOverlay
// Private gradient overlay view, same pattern as HomeViewController's HowToPlayGradientOverlay.
// Lives here instead of being shared so each screen can tune its own gradient independently.
private class SetupGradientOverlay: UIView {
    var topColor: UIColor = .clear { didSet { updateColors() } }
    var bottomColor: UIColor = .clear { didSet { updateColors() } }

    override class var layerClass: AnyClass { CAGradientLayer.self }
    private var gradientLayer: CAGradientLayer { layer as! CAGradientLayer }

    override init(frame: CGRect) {
        super.init(frame: frame)
        gradientLayer.startPoint = CGPoint(x: 0.5, y: 0)
        gradientLayer.endPoint = CGPoint(x: 0.5, y: 1)
        isUserInteractionEnabled = false
    }

    required init?(coder: NSCoder) { fatalError("init(coder:) not implemented") }

    private func updateColors() {
        gradientLayer.colors = [topColor.cgColor, bottomColor.cgColor]
    }
}
