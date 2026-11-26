import UIKit

/// Minimal in-memory image cache. Replace with a disk-backed loader if needed.
final class ImageLoader {
    static let shared = ImageLoader()
    private let cache = NSCache<NSURL, UIImage>()

    func image(for url: URL) async -> UIImage? {
        if let cached = cache.object(forKey: url as NSURL) { return cached }
        guard let (data, _) = try? await URLSession.shared.data(from: url), let img = UIImage(data: data) else { return nil }
        cache.setObject(img, forKey: url as NSURL)
        return img
    }
}

extension UIImageView {
    /// Loads into the view; the returned task should be cancelled on reuse.
    @discardableResult
    func load(_ url: URL?) -> Task<Void, Never>? {
        image = nil
        guard let url else { return nil }
        return Task { [weak self] in
            let img = await ImageLoader.shared.image(for: url)
            if !Task.isCancelled { self?.image = img }
        }
    }
}
