import UIKit

final class SearchViewController: ProductListViewController, UISearchBarDelegate {
    private var term = ""

    init(env: AppEnvironment) {
        super.init(env: env, title: "Search", load: { [] })
        autoLoad = false
        emptyMessage = "No products match your search."
        load = { [weak self] in
            guard let self, !self.term.isEmpty else { return [] }
            return [ProductSection(title: "Results", products: try await self.env.catalog.search(self.term))]
        }
    }
    required init?(coder: NSCoder) { fatalError("init(coder:) not used") }

    override func viewDidLoad() {
        super.viewDidLoad()
        let search = UISearchController(searchResultsController: nil)
        search.searchBar.placeholder = "Search products"
        search.searchBar.delegate = self
        search.obscuresBackgroundDuringPresentation = false
        navigationItem.searchController = search
        navigationItem.hidesSearchBarWhenScrolling = false
        showMessage("Search for a product, e.g. “shirt”, “ring” or “drive”.")
    }

    // Fires on the keyboard's Search key / button.
    func searchBarSearchButtonClicked(_ searchBar: UISearchBar) {
        term = (searchBar.text ?? "").trimmingCharacters(in: .whitespacesAndNewlines)
        searchBar.resignFirstResponder()
        guard !term.isEmpty else { return }
        reload()
    }
}
