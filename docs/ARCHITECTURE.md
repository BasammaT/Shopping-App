# Architecture

### iOS structure
```
App/        AppDelegate (composition root, AppEnvironment DI), RootTabBarController
Core/       Models, APIClient (URLSession), Repositories (protocols + Remote impl), EnquiryForm(+ViewModel)
UI/         Theme, ImageLoader (NSCache), ProductCell, SectionHeaderView, StateView (loading/error/retry)
Features/   ProductListViewController (reusable grid), CategoriesVC, SearchVC, ProductDetailVC, EnquiryVC
```
Pattern: view controllers → repository protocols (Repository pattern, as in the reference app) → `APIClient`. One reusable `ProductListViewController` (diffable data source + compositional layout) renders Home, Category and Search; each is just a different `load` closure returning `[ProductSection]`. Only the enquiry form has real logic, so only it gets a view model (`EnquiryViewModel`, observed through a single `onChange` closure). Navigation is plain `UINavigationController` pushes from the screen that owns the selection; introduce coordinators only if flows grow.

