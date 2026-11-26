import UIKit

/// Dependencies handed to each screen. Swap the repositories for mocks in tests.
struct AppEnvironment {
    let catalog: CatalogRepository
    let enquiries: EnquiryRepository

    static func live() -> AppEnvironment {
        let urlString = Bundle.main.object(forInfoDictionaryKey: "API_BASE_URL") as? String ?? "https://fakestoreapi.com"
        let repo = RemoteRepository(api: APIClient(baseURL: URL(string: urlString)!))
        return AppEnvironment(catalog: repo, enquiries: repo)
    }
}

@main
final class AppDelegate: UIResponder, UIApplicationDelegate {
    var window: UIWindow?

    func application(_ application: UIApplication,
                     didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?) -> Bool {
        let window = UIWindow(frame: UIScreen.main.bounds)
        window.tintColor = Theme.accent
        window.rootViewController = RootTabBarController(env: .live())
        window.makeKeyAndVisible()
        self.window = window
        return true
    }
}

final class RootTabBarController: UITabBarController {
    init(env: AppEnvironment) {
        super.init(nibName: nil, bundle: nil)

        let home = ProductListViewController(env: env, title: "Shop") { [catalog = env.catalog] in
            [ProductSection(title: "Top rated", products: try await catalog.featured())]
        }
        func tab(_ vc: UIViewController, _ title: String, _ icon: String) -> UINavigationController {
            let nav = UINavigationController(rootViewController: vc)
            nav.navigationBar.prefersLargeTitles = true
            nav.tabBarItem = UITabBarItem(title: title, image: UIImage(systemName: icon), selectedImage: nil)
            return nav
        }
        viewControllers = [
            tab(home, "Home", "house"),
            tab(CategoriesViewController(env: env), "Categories", "square.grid.2x2"),
            tab(SearchViewController(env: env), "Search", "magnifyingglass"),
        ]
    }
    required init?(coder: NSCoder) { fatalError("init(coder:) not used") }
}
