# Change shared infrastructure

- Keep evaluation, shared option declarations, package-set construction and checks here.
- Discover features, hosts and shells automatically. Keep their names and deployment decisions out of infrastructure.
- Prefer Nixpkgs and flake-parts interfaces. Extract a helper only for a recurring decision or invariant.
