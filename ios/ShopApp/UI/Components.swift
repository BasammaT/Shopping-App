import UIKit

final class ProductCell: UICollectionViewCell {
    private let imageContainer = UIView()
    private let imageView = UIImageView()
    private let titleLabel = UILabel()
    private let priceLabel = UILabel()
    private let ratingLabel = UILabel()
    private var imageTask: Task<Void, Never>?

    override init(frame: CGRect) {
        super.init(frame: frame)
        imageContainer.backgroundColor = Theme.card
        imageContainer.layer.cornerRadius = Theme.radius
        imageContainer.clipsToBounds = true
        imageView.contentMode = .scaleAspectFit
        imageView.translatesAutoresizingMaskIntoConstraints = false
        imageContainer.addSubview(imageView)

        titleLabel.font = .preferredFont(forTextStyle: .subheadline)
        titleLabel.numberOfLines = 2
        priceLabel.font = .preferredFont(forTextStyle: .subheadline).bold()
        ratingLabel.font = .preferredFont(forTextStyle: .caption1)
        ratingLabel.textColor = .systemOrange
        ratingLabel.setContentHuggingPriority(.required, for: .horizontal)

        let bottom = UIStackView(arrangedSubviews: [priceLabel, ratingLabel])
        let stack = UIStackView(arrangedSubviews: [imageContainer, titleLabel, bottom])
        stack.axis = .vertical
        stack.spacing = 8
        stack.translatesAutoresizingMaskIntoConstraints = false
        contentView.addSubview(stack)

        NSLayoutConstraint.activate([
            stack.topAnchor.constraint(equalTo: contentView.topAnchor),
            stack.leadingAnchor.constraint(equalTo: contentView.leadingAnchor),
            stack.trailingAnchor.constraint(equalTo: contentView.trailingAnchor),
            stack.bottomAnchor.constraint(equalTo: contentView.bottomAnchor),
            imageContainer.heightAnchor.constraint(equalTo: imageContainer.widthAnchor, multiplier: 1.15),
            imageView.topAnchor.constraint(equalTo: imageContainer.topAnchor, constant: 16),
            imageView.bottomAnchor.constraint(equalTo: imageContainer.bottomAnchor, constant: -16),
            imageView.leadingAnchor.constraint(equalTo: imageContainer.leadingAnchor, constant: 16),
            imageView.trailingAnchor.constraint(equalTo: imageContainer.trailingAnchor, constant: -16),
        ])
    }
    required init?(coder: NSCoder) { fatalError("init(coder:) not used") }

    func configure(with product: Product) {
        titleLabel.text = product.title
        priceLabel.text = Format.price(product.price)
        ratingLabel.text = Format.rating(product.rating)
        imageTask?.cancel()
        imageTask = imageView.load(product.imageUrl)
    }

    override func prepareForReuse() {
        super.prepareForReuse()
        imageTask?.cancel()
        imageView.image = nil
    }
}

final class SectionHeaderView: UICollectionReusableView {
    let label = UILabel()
    override init(frame: CGRect) {
        super.init(frame: frame)
        label.font = .preferredFont(forTextStyle: .title2).bold()
        label.translatesAutoresizingMaskIntoConstraints = false
        addSubview(label)
        NSLayoutConstraint.activate([
            label.topAnchor.constraint(equalTo: topAnchor, constant: 8),
            label.bottomAnchor.constraint(equalTo: bottomAnchor, constant: -4),
            label.leadingAnchor.constraint(equalTo: leadingAnchor),
            label.trailingAnchor.constraint(equalTo: trailingAnchor),
        ])
    }
    required init?(coder: NSCoder) { fatalError("init(coder:) not used") }
}

/// Loading / message / error-with-retry overlay used as a backgroundView.
final class StateView: UIView {
    enum State { case hidden, loading, message(String), error(String) }
    var onRetry: (() -> Void)?

    private let spinner = UIActivityIndicatorView(style: .medium)
    private let label = UILabel()
    private let retry = UIButton(type: .system)

    override init(frame: CGRect) {
        super.init(frame: frame)
        label.font = .preferredFont(forTextStyle: .body)
        label.textColor = .secondaryLabel
        label.textAlignment = .center
        label.numberOfLines = 0
        retry.setTitle("Try again", for: .normal)
        retry.addAction(UIAction { [weak self] _ in self?.onRetry?() }, for: .touchUpInside)
        let stack = UIStackView(arrangedSubviews: [spinner, label, retry])
        stack.axis = .vertical
        stack.spacing = 12
        stack.alignment = .center
        stack.translatesAutoresizingMaskIntoConstraints = false
        addSubview(stack)
        NSLayoutConstraint.activate([
            stack.centerYAnchor.constraint(equalTo: centerYAnchor, constant: -40),
            stack.leadingAnchor.constraint(equalTo: leadingAnchor, constant: 32),
            stack.trailingAnchor.constraint(equalTo: trailingAnchor, constant: -32),
        ])
        show(.hidden)
    }
    required init?(coder: NSCoder) { fatalError("init(coder:) not used") }

    func show(_ state: State) {
        isHidden = false
        spinner.stopAnimating()
        label.isHidden = true
        retry.isHidden = true
        switch state {
        case .hidden: isHidden = true
        case .loading: spinner.startAnimating()
        case .message(let m): label.text = m; label.isHidden = false
        case .error(let m): label.text = m; label.isHidden = false; retry.isHidden = false
        }
    }
}

extension UIFont {
    func bold() -> UIFont { UIFont(descriptor: fontDescriptor.withSymbolicTraits(.traitBold) ?? fontDescriptor, size: 0) }
}
