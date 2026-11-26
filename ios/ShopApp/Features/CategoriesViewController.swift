import UIKit

final class CategoriesViewController: UITableViewController {
    private let env: AppEnvironment
    private var categories: [Category] = []
    private let stateView = StateView()
    private var task: Task<Void, Never>?

    init(env: AppEnvironment) {
        self.env = env
        super.init(style: .insetGrouped)
        title = "Categories"
    }
    required init?(coder: NSCoder) { fatalError("init(coder:) not used") }

    override func viewDidLoad() {
        super.viewDidLoad()
        tableView.register(UITableViewCell.self, forCellReuseIdentifier: "cell")
        tableView.backgroundView = stateView
        stateView.onRetry = { [weak self] in self?.reload() }
        reload()
    }

    private func reload() {
        task?.cancel()
        stateView.show(.loading)
        task = Task { [weak self] in
            guard let self else { return }
            do {
                categories = try await env.catalog.categories()
                tableView.reloadData()
                stateView.show(categories.isEmpty ? .message("No categories yet.") : .hidden)
            } catch is CancellationError { return }
            catch let e as URLError where e.code == .cancelled { return }
            catch { stateView.show(.error(error.localizedDescription)) }
        }
    }

    override func tableView(_ tv: UITableView, numberOfRowsInSection section: Int) -> Int { categories.count }

    override func tableView(_ tv: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = tv.dequeueReusableCell(withIdentifier: "cell", for: indexPath)
        var content = cell.defaultContentConfiguration()
        content.text = categories[indexPath.row].name
        cell.contentConfiguration = content
        cell.accessoryType = .disclosureIndicator
        return cell
    }

    override func tableView(_ tv: UITableView, didSelectRowAt indexPath: IndexPath) {
        tv.deselectRow(at: indexPath, animated: true)
        let category = categories[indexPath.row]
        let vc = ProductListViewController(env: env, title: category.name) { [catalog = env.catalog] in
            let result = try await catalog.products(in: category)
            return [ProductSection(title: "Top rated", products: result.topRated),
                    ProductSection(title: "More in \(category.name)", products: result.more)]
        }
        vc.navigationItem.largeTitleDisplayMode = .never
        navigationController?.pushViewController(vc, animated: true)
    }
}
