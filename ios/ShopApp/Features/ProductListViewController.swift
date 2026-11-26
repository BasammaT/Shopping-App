import UIKit

struct ProductSection { let title: String; let products: [Product] }

/// One reusable 2-column product grid. Home, category and search are just different `load` closures.
class ProductListViewController: UIViewController, UICollectionViewDelegate {
    let env: AppEnvironment
    var load: () async throws -> [ProductSection]
    var emptyMessage = "No products to show."
    var autoLoad = true

    private let stateView = StateView()
    private var task: Task<Void, Never>?
    private var collectionView: UICollectionView!
    private var dataSource: UICollectionViewDiffableDataSource<String, Product>!

    init(env: AppEnvironment, title: String, load: @escaping () async throws -> [ProductSection]) {
        self.env = env
        self.load = load
        super.init(nibName: nil, bundle: nil)
        self.title = title
    }
    required init?(coder: NSCoder) { fatalError("init(coder:) not used") }

    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = .systemBackground

        collectionView = UICollectionView(frame: view.bounds, collectionViewLayout: Self.makeLayout())
        collectionView.autoresizingMask = [.flexibleWidth, .flexibleHeight]
        collectionView.delegate = self
        collectionView.backgroundView = stateView
        collectionView.alwaysBounceVertical = true
        let refresh = UIRefreshControl()
        refresh.addAction(UIAction { [weak self] _ in self?.reload() }, for: .valueChanged)
        collectionView.refreshControl = refresh
        view.addSubview(collectionView)

        let cell = UICollectionView.CellRegistration<ProductCell, Product> { cell, _, product in cell.configure(with: product) }
        dataSource = UICollectionViewDiffableDataSource(collectionView: collectionView) { cv, indexPath, product in
            cv.dequeueConfiguredReusableCell(using: cell, for: indexPath, item: product)
        }
        let header = UICollectionView.SupplementaryRegistration<SectionHeaderView>(
            elementKind: UICollectionView.elementKindSectionHeader
        ) { [weak self] view, _, indexPath in
            view.label.text = self?.dataSource.snapshot().sectionIdentifiers[indexPath.section]
        }
        dataSource.supplementaryViewProvider = { cv, _, indexPath in
            cv.dequeueConfiguredReusableSupplementary(using: header, for: indexPath)
        }

        stateView.onRetry = { [weak self] in self?.reload() }
        if autoLoad { reload() }
    }

    func showMessage(_ text: String) { stateView.show(.message(text)) }

    func reload() {
        task?.cancel()
        if dataSource.snapshot().numberOfItems == 0 { stateView.show(.loading) }
        task = Task { [weak self] in
            guard let self else { return }
            do { apply(try await load()) }
            catch is CancellationError { return }
            catch let e as URLError where e.code == .cancelled { return }
            catch {
                var empty = NSDiffableDataSourceSnapshot<String, Product>()
                empty.deleteAllItems()
                await dataSource.apply(empty, animatingDifferences: false)
                stateView.show(.error(error.localizedDescription))
            }
            collectionView.refreshControl?.endRefreshing()
        }
    }

    private func apply(_ sections: [ProductSection]) {
        let sections = sections.filter { !$0.products.isEmpty }
        var snapshot = NSDiffableDataSourceSnapshot<String, Product>()
        for s in sections {
            snapshot.appendSections([s.title])
            snapshot.appendItems(s.products, toSection: s.title)
        }
        dataSource.apply(snapshot, animatingDifferences: false)
        stateView.show(sections.isEmpty ? .message(emptyMessage) : .hidden)
    }

    func collectionView(_ collectionView: UICollectionView, didSelectItemAt indexPath: IndexPath) {
        collectionView.deselectItem(at: indexPath, animated: true)
        guard let product = dataSource.itemIdentifier(for: indexPath) else { return }
        navigationController?.pushViewController(ProductDetailViewController(product: product, env: env), animated: true)
    }

    private static func makeLayout() -> UICollectionViewLayout {
        let item = NSCollectionLayoutItem(layoutSize: .init(widthDimension: .fractionalWidth(0.5), heightDimension: .estimated(290)))
        let group = NSCollectionLayoutGroup.horizontal(
            layoutSize: .init(widthDimension: .fractionalWidth(1), heightDimension: .estimated(290)), subitems: [item])
        group.interItemSpacing = .fixed(14)
        let section = NSCollectionLayoutSection(group: group)
        section.interGroupSpacing = 20
        section.contentInsets = .init(top: 8, leading: 16, bottom: 24, trailing: 16)
        section.boundarySupplementaryItems = [NSCollectionLayoutBoundarySupplementaryItem(
            layoutSize: .init(widthDimension: .fractionalWidth(1), heightDimension: .estimated(40)),
            elementKind: UICollectionView.elementKindSectionHeader, alignment: .top)]
        return UICollectionViewCompositionalLayout(section: section)
    }
}
