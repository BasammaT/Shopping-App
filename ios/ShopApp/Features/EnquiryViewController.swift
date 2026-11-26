import UIKit

final class EnquiryViewController: UIViewController, UITextViewDelegate {
    private let model: EnquiryViewModel
    private let nameField = UITextField(), emailField = UITextField(), phoneField = UITextField()
    private let messageView = UITextView()
    private let errorLabel = UILabel()
    private let sendButton = UIButton(type: .system)
    private let formStack = UIStackView()
    private let thankYou = UIStackView()

    init(product: Product, repo: EnquiryRepository) {
        model = EnquiryViewModel(product: product, repo: repo)
        super.init(nibName: nil, bundle: nil)
        title = "Enquire"
    }
    required init?(coder: NSCoder) { fatalError("init(coder:) not used") }

    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = .systemBackground
        navigationItem.leftBarButtonItem = UIBarButtonItem(systemItem: .close, primaryAction: UIAction { [weak self] _ in
            self?.dismiss(animated: true)
        })

        let product = UILabel()
        product.text = model.product.title
        product.font = .preferredFont(forTextStyle: .subheadline)
        product.textColor = .secondaryLabel
        product.numberOfLines = 2

        func style(_ f: UITextField, _ placeholder: String, content: UITextContentType?, keyboard: UIKeyboardType = .default) {
            f.placeholder = placeholder
            f.borderStyle = .roundedRect
            f.textContentType = content
            f.keyboardType = keyboard
            f.autocapitalizationType = keyboard == .emailAddress ? .none : .words
            f.addAction(UIAction { [weak self] _ in self?.fieldsChanged() }, for: .editingChanged)
        }
        style(nameField, "Name", content: .name)
        style(emailField, "Email", content: .emailAddress, keyboard: .emailAddress)
        style(phoneField, "Phone (optional)", content: .telephoneNumber, keyboard: .phonePad)

        messageView.font = .preferredFont(forTextStyle: .body)
        messageView.layer.cornerRadius = 8
        messageView.layer.borderWidth = 1
        messageView.layer.borderColor = UIColor.separator.cgColor
        messageView.delegate = self
        messageView.heightAnchor.constraint(equalToConstant: 120).isActive = true

        errorLabel.textColor = .systemRed
        errorLabel.font = .preferredFont(forTextStyle: .footnote)
        errorLabel.numberOfLines = 0
        errorLabel.isHidden = true

        var config = UIButton.Configuration.filled()
        config.title = "Send enquiry"
        config.buttonSize = .large
        config.cornerStyle = .large
        sendButton.configuration = config
        sendButton.addAction(UIAction { [weak self] _ in self?.send() }, for: .touchUpInside)

        [product, nameField, emailField, phoneField, messageView, errorLabel, sendButton].forEach(formStack.addArrangedSubview)
        formStack.axis = .vertical
        formStack.spacing = 12

        buildThankYou()

        let scroll = UIScrollView()
        scroll.keyboardDismissMode = .interactive
        scroll.translatesAutoresizingMaskIntoConstraints = false
        formStack.translatesAutoresizingMaskIntoConstraints = false
        scroll.addSubview(formStack)
        thankYou.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(scroll)
        view.addSubview(thankYou)
        NSLayoutConstraint.activate([
            scroll.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor),
            scroll.bottomAnchor.constraint(equalTo: view.keyboardLayoutGuide.topAnchor),
            scroll.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            scroll.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            formStack.topAnchor.constraint(equalTo: scroll.contentLayoutGuide.topAnchor, constant: 16),
            formStack.bottomAnchor.constraint(equalTo: scroll.contentLayoutGuide.bottomAnchor, constant: -16),
            formStack.leadingAnchor.constraint(equalTo: scroll.frameLayoutGuide.leadingAnchor, constant: 16),
            formStack.trailingAnchor.constraint(equalTo: scroll.frameLayoutGuide.trailingAnchor, constant: -16),
            thankYou.centerYAnchor.constraint(equalTo: view.centerYAnchor, constant: -40),
            thankYou.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 32),
            thankYou.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -32),
        ])

        model.onChange = { [weak self] in self?.render() }
        render()
    }

    private func buildThankYou() {
        let icon = UIImageView(image: UIImage(systemName: "checkmark.circle.fill"))
        icon.tintColor = .systemGreen
        icon.preferredSymbolConfiguration = .init(pointSize: 60)
        let title = UILabel()
        title.text = "Thank you!"
        title.font = .preferredFont(forTextStyle: .title1).bold()
        let body = UILabel()
        body.text = "We've received your enquiry about “\(model.product.title)” and will be in touch soon."
        body.numberOfLines = 0
        body.textAlignment = .center
        body.textColor = .secondaryLabel
        var config = UIButton.Configuration.filled()
        config.title = "Done"
        let done = UIButton(configuration: config, primaryAction: UIAction { [weak self] _ in self?.dismiss(animated: true) })
        [icon, title, body, done].forEach(thankYou.addArrangedSubview)
        thankYou.axis = .vertical
        thankYou.alignment = .center
        thankYou.spacing = 12
        thankYou.isHidden = true
    }

    private func fieldsChanged() {
        model.form.name = nameField.text ?? ""
        model.form.email = emailField.text ?? ""
        model.form.phone = phoneField.text ?? ""
        model.form.message = messageView.text
        render()
    }
    func textViewDidChange(_ textView: UITextView) { fieldsChanged() }

    private func send() {
        view.endEditing(true)
        Task { await model.submit() }
    }

    private func render() {
        let emailInvalid = !model.form.email.isEmpty && !model.form.isEmailValid
        sendButton.isEnabled = model.form.isValid && model.status != .sending
        sendButton.configuration?.showsActivityIndicator = model.status == .sending
        switch model.status {
        case .failed(let message): errorLabel.text = message
        default: errorLabel.text = emailInvalid ? "Enter a valid email address" : nil
        }
        errorLabel.isHidden = errorLabel.text == nil
        let sent = model.status == .sent
        formStack.superview?.isHidden = sent
        thankYou.isHidden = !sent
    }
}
