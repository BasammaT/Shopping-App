import UIKit

final class ProductDetailViewController: UIViewController {
    private let product: Product
    private let env: AppEnvironment
    private var imageTask: Task<Void, Never>?

    init(product: Product, env: AppEnvironment) {
        self.product = product
        self.env = env
        super.init(nibName: nil, bundle: nil)
        title = "Product Detail"
    }
    required init?(coder: NSCoder) { fatalError("init(coder:) not used") }
    deinit { imageTask?.cancel() }

    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = .systemBackground
        navigationItem.largeTitleDisplayMode = .never

        // Image card
        let imageView = UIImageView()
        imageView.contentMode = .scaleAspectFit
        imageView.translatesAutoresizingMaskIntoConstraints = false
        let card = UIView()
        card.backgroundColor = Theme.card
        card.layer.cornerRadius = Theme.radius
        card.addSubview(imageView)
        NSLayoutConstraint.activate([
            card.heightAnchor.constraint(equalToConstant: 300),
            imageView.topAnchor.constraint(equalTo: card.topAnchor, constant: 20),
            imageView.bottomAnchor.constraint(equalTo: card.bottomAnchor, constant: -20),
            imageView.leadingAnchor.constraint(equalTo: card.leadingAnchor, constant: 20),
            imageView.trailingAnchor.constraint(equalTo: card.trailingAnchor, constant: -20),
        ])
        imageTask = imageView.load(product.imageUrl)

        func label(_ text: String, _ style: UIFont.TextStyle, bold: Bool = false, color: UIColor = .label) -> UILabel {
            let l = UILabel()
            l.text = text
            l.numberOfLines = 0
            l.textColor = color
            l.font = bold ? .preferredFont(forTextStyle: style).bold() : .preferredFont(forTextStyle: style)
            return l
        }
        let price = label(Format.price(product.price), .title2, bold: true)
        let rating = label("\(Format.rating(product.rating))  (\(product.rating.count))", .subheadline, color: .systemOrange)
        rating.setContentHuggingPriority(.required, for: .horizontal)
        let priceRow = UIStackView(arrangedSubviews: [price, rating])
        priceRow.alignment = .firstBaseline

        let descriptionTitle = label("Description", .headline, bold: true)

        let stack = UIStackView(arrangedSubviews: [
            card,
            label(product.category.capitalized, .caption1, color: .secondaryLabel),
            label(product.title, .title3, bold: true),
            priceRow,
            descriptionTitle,
            label(product.description, .body, color: .secondaryLabel),
        ])
        stack.axis = .vertical
        stack.spacing = 12
        stack.setCustomSpacing(6, after: descriptionTitle)
        stack.translatesAutoresizingMaskIntoConstraints = false

        let scroll = UIScrollView()
        scroll.translatesAutoresizingMaskIntoConstraints = false
        scroll.addSubview(stack)

        // Pinned Enquire bar
        var config = UIButton.Configuration.filled()
        config.title = "Enquire"
        config.buttonSize = .large
        config.cornerStyle = .large
        let button = UIButton(configuration: config, primaryAction: UIAction { [weak self] _ in self?.enquire() })
        button.translatesAutoresizingMaskIntoConstraints = false
        let bar = UIView()
        bar.backgroundColor = .systemBackground
        bar.translatesAutoresizingMaskIntoConstraints = false
        bar.addSubview(button)

        view.addSubview(scroll)
        view.addSubview(bar)
        NSLayoutConstraint.activate([
            scroll.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor),
            scroll.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            scroll.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            scroll.bottomAnchor.constraint(equalTo: bar.topAnchor),
            stack.topAnchor.constraint(equalTo: scroll.contentLayoutGuide.topAnchor, constant: 16),
            stack.bottomAnchor.constraint(equalTo: scroll.contentLayoutGuide.bottomAnchor, constant: -16),
            stack.leadingAnchor.constraint(equalTo: scroll.frameLayoutGuide.leadingAnchor, constant: 16),
            stack.trailingAnchor.constraint(equalTo: scroll.frameLayoutGuide.trailingAnchor, constant: -16),
            bar.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            bar.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            bar.bottomAnchor.constraint(equalTo: view.safeAreaLayoutGuide.bottomAnchor),
            button.topAnchor.constraint(equalTo: bar.topAnchor, constant: 12),
            button.bottomAnchor.constraint(equalTo: bar.bottomAnchor, constant: -12),
            button.leadingAnchor.constraint(equalTo: bar.leadingAnchor, constant: 16),
            button.trailingAnchor.constraint(equalTo: bar.trailingAnchor, constant: -16),
        ])
    }

    private func enquire() {
        let vc = EnquiryViewController(product: product, repo: env.enquiries)
        present(UINavigationController(rootViewController: vc), animated: true)
    }
}
