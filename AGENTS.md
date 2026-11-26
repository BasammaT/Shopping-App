# Agent instructions
- Architecture: iOS Views → Repository protocols → APIClient → data source. called fakestoreapi.com from the iOS app.
- Keep code minimal; prefer extending seams (`ProductProvider` `Theme`) over adding layers.
- iOS: UIKit, programmatic (no storyboards/XIBs), iOS 15+, no third-party deps; styling only in `UI/Theme.swift`. Reuse `ProductListViewController` for any product grid.
