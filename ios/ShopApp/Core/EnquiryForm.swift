import Foundation

/// Pure validation + payload building; mirrors the server's zod schema for instant feedback.
struct EnquiryForm {
    var name = ""
    var email = ""
    var phone = ""
    var message = ""

    var isEmailValid: Bool {
        email.trimmed.range(of: #"^[^@\s]+@[^@\s]+\.[^@\s]+$"#, options: .regularExpression) != nil
    }
    var isValid: Bool { !name.trimmed.isEmpty && isEmailValid && !message.trimmed.isEmpty }

    func payload(productId: Int) -> Enquiry {
        Enquiry(productId: productId, name: name.trimmed, email: email.trimmed,
                phone: phone.trimmed.isEmpty ? nil : phone.trimmed, message: message.trimmed)
    }
}

private extension String { var trimmed: String { trimmingCharacters(in: .whitespacesAndNewlines) } }

@MainActor final class EnquiryViewModel {
    enum Status: Equatable { case editing, sending, sent, failed(String) }

    let product: Product
    var form = EnquiryForm()
    var onChange: (() -> Void)?
    private(set) var status: Status = .editing { didSet { onChange?() } }
    private let repo: EnquiryRepository

    init(product: Product, repo: EnquiryRepository) { self.product = product; self.repo = repo }

    func submit() async {
        guard form.isValid, status != .sending else { return }
        status = .sending
        do {
            try await repo.submit(form.payload(productId: product.id))
            status = .sent
        } catch { status = .failed(error.localizedDescription) }
    }
}
