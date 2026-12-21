# Grapethor Change Log

All notable changes to this project will be documented in this file.

The format is based on [Keep a Changelog](http://keepachangelog.com/) and this project adheres to [Semantic Versioning](http://semver.org/).


## [0.3.0] - 2026-12-21

- Require Ruby 3.3.1 or later and replace the generator's ActiveSupport dependency with dry-inflector.
- Default to Puma and generate Rack 3, Grape 4 and ActiveRecord 8.1 applications. Thin remains available.
- Fix generated CRUD tests, migrations, Swagger UI routing and Docker Compose database settings.
- Replace Travis CI with GitHub Actions and add weekly Dependabot checks.

## [0.2.3] - 2020-03-08
### Added
+ add 'puma' to server options

### Fixed
+ fix --path option for CLI
+ fix class descriptions for tests


## [0.2.2] - 2020-02-29
### Fixed
+ update rake requirement from ~> 10.0 to ~> 13.0
+ update thor from ~> 0.20 to ~> 1.0.1

## [0.2.1] - 2020-01-16
### Fixed
+ fix resource generator and utils tests


## [0.2.0] - 2019-04-17
### Changed
+ improve support for resource generator options


## [0.1.0] - 2019-04-10
### Added
+ migrate source code from rawongithub/graperator gem
