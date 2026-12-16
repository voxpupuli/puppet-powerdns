# Changelog

All notable changes to this project will be documented in this file.
Each new release typically also includes the latest modulesync defaults.
These should not affect the functionality of the module.

## [v8.1.0](https://github.com/voxpupuli/puppet-powerdns/tree/v8.1.0) (2026-12-16)

[Full Changelog](https://github.com/voxpupuli/puppet-powerdns/compare/v8.0.0...v8.1.0)

**Implemented enhancements:**

- Add recursor config parameter to powerdns class [\#287](https://github.com/voxpupuli/puppet-powerdns/pull/287) ([saz](https://github.com/saz))

## [v8.0.0](https://github.com/voxpupuli/puppet-powerdns/tree/v8.0.0) (2026-12-15)

[Full Changelog](https://github.com/voxpupuli/puppet-powerdns/compare/v7.0.0...v8.0.0)

**Breaking changes:**

- Set default PowerDNS authoritative version to 5.1 [\#272](https://github.com/voxpupuli/puppet-powerdns/pull/272) ([saz](https://github.com/saz))
- Drop support for Debian 11 [\#269](https://github.com/voxpupuli/puppet-powerdns/pull/269) ([saz](https://github.com/saz))
- Default recursor to 5.4 and derive config format from version [\#262](https://github.com/voxpupuli/puppet-powerdns/pull/262) ([saz](https://github.com/saz))

**Implemented enhancements:**

- Purge `pdns.d` and `recursor.d` directories by default [\#279](https://github.com/voxpupuli/puppet-powerdns/issues/279)
- Add support for Debian 13 [\#263](https://github.com/voxpupuli/puppet-powerdns/issues/263)
- Only require db\_root\_password when installing the database server [\#285](https://github.com/voxpupuli/puppet-powerdns/pull/285) ([saz](https://github.com/saz))
- Ignore database-only backend parameters for non-database backends [\#284](https://github.com/voxpupuli/puppet-powerdns/pull/284) ([saz](https://github.com/saz))
- Remove redundant absent config file resources [\#282](https://github.com/voxpupuli/puppet-powerdns/pull/282) ([saz](https://github.com/saz))
- Manage setuid and setgid for PowerDNS services [\#278](https://github.com/voxpupuli/puppet-powerdns/pull/278) ([alaunay](https://github.com/alaunay))
- Move authoritative service user defaults to Hiera [\#277](https://github.com/voxpupuli/puppet-powerdns/pull/277) ([alaunay](https://github.com/alaunay))
- Clean up tests for EOL recursor and authoritative versions [\#273](https://github.com/voxpupuli/puppet-powerdns/pull/273) ([saz](https://github.com/saz))
- Add support for Ubuntu 26.04 [\#271](https://github.com/voxpupuli/puppet-powerdns/pull/271) ([saz](https://github.com/saz))
- Add support for Debian 13 [\#268](https://github.com/voxpupuli/puppet-powerdns/pull/268) ([saz](https://github.com/saz))
- Add remote and pipe authoritative backends [\#246](https://github.com/voxpupuli/puppet-powerdns/pull/246) ([mbardelmeijer](https://github.com/mbardelmeijer))

**Fixed bugs:**

- Fix FreeBSD backend package names to YAML null [\#276](https://github.com/voxpupuli/puppet-powerdns/pull/276) ([alaunay](https://github.com/alaunay))

**Security fixes:**

- PowerDNS running as privileged user if config file is wrong [\#92](https://github.com/voxpupuli/puppet-powerdns/issues/92)

**Closed issues:**

- New release with YAML support [\#283](https://github.com/voxpupuli/puppet-powerdns/issues/283)
- Set default PowerDNS authoritative version to 5.1 [\#270](https://github.com/voxpupuli/puppet-powerdns/issues/270)
- Clean up tests for EOL recursor and authoritative versions [\#267](https://github.com/voxpupuli/puppet-powerdns/issues/267)
- Add support for `--enable-old-settings`? [\#266](https://github.com/voxpupuli/puppet-powerdns/issues/266)
- Drop support for Debian 11 [\#265](https://github.com/voxpupuli/puppet-powerdns/issues/265)
- Add support for Ubuntu 26.04 [\#264](https://github.com/voxpupuli/puppet-powerdns/issues/264)

**Merged pull requests:**

- Purge unmanaged pdns.d and recursor.d files by default [\#280](https://github.com/voxpupuli/puppet-powerdns/pull/280) ([saz](https://github.com/saz))
- Clean up README [\#275](https://github.com/voxpupuli/puppet-powerdns/pull/275) ([saz](https://github.com/saz))

## [v7.0.0](https://github.com/voxpupuli/puppet-powerdns/tree/v7.0.0) (2026-12-08)

[Full Changelog](https://github.com/voxpupuli/puppet-powerdns/compare/v6.0.0...v7.0.0)

**Breaking changes:**

- Add support for YAML config [\#234](https://github.com/voxpupuli/puppet-powerdns/pull/234) ([deric](https://github.com/deric))

**Implemented enhancements:**

- Update dependency puppetlabs/mysql to v18 [\#255](https://github.com/voxpupuli/puppet-powerdns/pull/255) ([pccibot](https://github.com/pccibot))
- puppetlabs/mysql: Allow 17.x & puppet/epel: Allow 6.x [\#253](https://github.com/voxpupuli/puppet-powerdns/pull/253) ([bastelfreak](https://github.com/bastelfreak))
- puppetlabs/stdlib: Allow 10.x [\#252](https://github.com/voxpupuli/puppet-powerdns/pull/252) ([bastelfreak](https://github.com/bastelfreak))
- Update requirements to allow OpenVox 9 [\#248](https://github.com/voxpupuli/puppet-powerdns/pull/248) ([sebastianrakel](https://github.com/sebastianrakel))
- Replace deprecated `create_resources()` with native puppet [\#236](https://github.com/voxpupuli/puppet-powerdns/pull/236) ([bastelfreak](https://github.com/bastelfreak))
- Allow puppetlabs/apt 11.x [\#233](https://github.com/voxpupuli/puppet-powerdns/pull/233) ([deric](https://github.com/deric))

**Fixed bugs:**

- Fix SQLite schema file path on RedHat [\#258](https://github.com/voxpupuli/puppet-powerdns/pull/258) ([saz](https://github.com/saz))
- Do not inherit pinned authoritative version for additional packages [\#257](https://github.com/voxpupuli/puppet-powerdns/pull/257) ([saz](https://github.com/saz))
- Fix/sqlite permissions [\#256](https://github.com/voxpupuli/puppet-powerdns/pull/256) ([saz](https://github.com/saz))
- fix error messages in types stating wrong field name [\#238](https://github.com/voxpupuli/puppet-powerdns/pull/238) ([trefzer](https://github.com/trefzer))
- set proper permissions on config files, fixes \#221 [\#223](https://github.com/voxpupuli/puppet-powerdns/pull/223) ([saz](https://github.com/saz))

**Closed issues:**

- Wrong permissions for sqlite [\#251](https://github.com/voxpupuli/puppet-powerdns/issues/251)
- Wrong SQLite schema file path for RedHat [\#250](https://github.com/voxpupuli/puppet-powerdns/issues/250)
- SQLite install fails with custom authoritative server version [\#249](https://github.com/voxpupuli/puppet-powerdns/issues/249)
- repo signing key expired for Ubuntu [\#244](https://github.com/voxpupuli/puppet-powerdns/issues/244)
- powerdns-sqlite3-create-tables fail on Rocky9 [\#242](https://github.com/voxpupuli/puppet-powerdns/issues/242)
- support for powerdns auth versions 5.x [\#230](https://github.com/voxpupuli/puppet-powerdns/issues/230)
- Wrong permissions of recursor.conf prevents start [\#221](https://github.com/voxpupuli/puppet-powerdns/issues/221)
- New config format [\#172](https://github.com/voxpupuli/puppet-powerdns/issues/172)

**Merged pull requests:**

- Support authoritative 5.x version \(\#230\) [\#232](https://github.com/voxpupuli/puppet-powerdns/pull/232) ([deric](https://github.com/deric))
- Switch to modern apt keyrings [\#231](https://github.com/voxpupuli/puppet-powerdns/pull/231) ([deric](https://github.com/deric))
- fix: update from org sensson to voxpupuli [\#222](https://github.com/voxpupuli/puppet-powerdns/pull/222) ([TheMeier](https://github.com/TheMeier))

## [v6.0.0](https://github.com/voxpupuli/puppet-powerdns/tree/v6.0.0) (2025-08-05)

[Full Changelog](https://github.com/voxpupuli/puppet-powerdns/compare/v5.2.1...v6.0.0)

**Breaking changes:**

- Drop puppet, update openvox minimum version to 8.19 [\#220](https://github.com/voxpupuli/puppet-powerdns/pull/220) ([TheMeier](https://github.com/TheMeier))
- drop db\_dir parameter [\#218](https://github.com/voxpupuli/puppet-powerdns/pull/218) ([saz](https://github.com/saz))
- drop archlinux from supported OS, as mysql module isn't supporting it [\#208](https://github.com/voxpupuli/puppet-powerdns/pull/208) ([saz](https://github.com/saz))
- remove EOL Ubuntu 18.04 and Debian 10 [\#192](https://github.com/voxpupuli/puppet-powerdns/pull/192) ([saz](https://github.com/saz))
- remove EOL CentOS 8 [\#190](https://github.com/voxpupuli/puppet-powerdns/pull/190) ([saz](https://github.com/saz))
- remove code related to EOL Debian/Ubuntu releases [\#183](https://github.com/voxpupuli/puppet-powerdns/pull/183) ([saz](https://github.com/saz))
- Remove eol oraclelinux [\#182](https://github.com/voxpupuli/puppet-powerdns/pull/182) ([saz](https://github.com/saz))
- Remove eol centos [\#180](https://github.com/voxpupuli/puppet-powerdns/pull/180) ([saz](https://github.com/saz))
- Remove eol redhat [\#179](https://github.com/voxpupuli/puppet-powerdns/pull/179) ([saz](https://github.com/saz))
- drop EOL Scientific as supported OS [\#177](https://github.com/voxpupuli/puppet-powerdns/pull/177) ([saz](https://github.com/saz))

**Implemented enhancements:**

- Allow puppetlabs/apt 10.x [\#205](https://github.com/voxpupuli/puppet-powerdns/pull/205) ([smortex](https://github.com/smortex))
- metadata.json: Add OpenVox [\#200](https://github.com/voxpupuli/puppet-powerdns/pull/200) ([jstraw](https://github.com/jstraw))
- allow puppetlabs/mysql 16.X [\#197](https://github.com/voxpupuli/puppet-powerdns/pull/197) ([saz](https://github.com/saz))
- update recursor version to 5.0, authoritative version to 4.9 [\#195](https://github.com/voxpupuli/puppet-powerdns/pull/195) ([saz](https://github.com/saz))
- replace params.pp with hiera data [\#184](https://github.com/voxpupuli/puppet-powerdns/pull/184) ([saz](https://github.com/saz))
- add RedHat/CentOS/OracleLinux 8/9 and Debian 11/12 as supported OS [\#178](https://github.com/voxpupuli/puppet-powerdns/pull/178) ([saz](https://github.com/saz))

**Fixed bugs:**

- run sqlite backend table creation as user pdns, fixes \#211 [\#212](https://github.com/voxpupuli/puppet-powerdns/pull/212) ([saz](https://github.com/saz))
- replace hard-coded pdns group, fixes \#202 [\#209](https://github.com/voxpupuli/puppet-powerdns/pull/209) ([saz](https://github.com/saz))
- fix: parameter type error messages [\#201](https://github.com/voxpupuli/puppet-powerdns/pull/201) ([pdemonaco](https://github.com/pdemonaco))
- require package before trying to manage config file [\#198](https://github.com/voxpupuli/puppet-powerdns/pull/198) ([saz](https://github.com/saz))
- set "undef" as default value for backend packages [\#196](https://github.com/voxpupuli/puppet-powerdns/pull/196) ([saz](https://github.com/saz))
- fix schema file paths on RedHat based OS [\#194](https://github.com/voxpupuli/puppet-powerdns/pull/194) ([saz](https://github.com/saz))
- remove unused powertools yum repo [\#191](https://github.com/voxpupuli/puppet-powerdns/pull/191) ([saz](https://github.com/saz))
- correct pdns.conf permissions on Redhat derivatives [\#185](https://github.com/voxpupuli/puppet-powerdns/pull/185) ([pdemonaco](https://github.com/pdemonaco))
- pin recursor apt source with higher priority [\#176](https://github.com/voxpupuli/puppet-powerdns/pull/176) ([saz](https://github.com/saz))

**Closed issues:**

- If pdns.conf missing or removed, it isn't re-created [\#202](https://github.com/voxpupuli/puppet-powerdns/issues/202)
- Ensure correct `LICENSE`. [\#188](https://github.com/voxpupuli/puppet-powerdns/issues/188)

## [v5.2.1](https://github.com/voxpupuli/puppet-powerdns/tree/v5.2.1) (2025-03-05)

[Full Changelog](https://github.com/voxpupuli/puppet-powerdns/compare/v5.2.0...v5.2.1)

**Fixed bugs:**

- fix regex to get repo version [\#175](https://github.com/voxpupuli/puppet-powerdns/pull/175) ([saz](https://github.com/saz))

## [v5.2.0](https://github.com/voxpupuli/puppet-powerdns/tree/v5.2.0) (2025-02-17)

### What's Changed

* PostgreSQL backend: make powerdns a database owner by @nixargh in <https://github.com/sensson/puppet-powerdns/pull/173>

### New Contributors

* @nixargh made their first contribution in <https://github.com/sensson/puppet-powerdns/pull/173>

**Full Changelog**: <https://github.com/sensson/puppet-powerdns/compare/v5.1.0...v5.2.0>

## v5.1.0 - 2025-02-13

### What's Changed

* Update forward_zones.conf.erb to remove .sort by @akremer in <https://github.com/sensson/puppet-powerdns/pull/170>
* Add lmdb backend option by @Heidistein in <https://github.com/sensson/puppet-powerdns/pull/174>

### New Contributors

* @akremer made their first contribution in <https://github.com/sensson/puppet-powerdns/pull/170>
* @Heidistein made their first contribution in <https://github.com/sensson/puppet-powerdns/pull/174>

**Full Changelog**: <https://github.com/sensson/puppet-powerdns/compare/v5.0.0...v5.1.0>

## v5.0.0 - 2024-02-20

Version 4.1.0 included #163, which a backwards incompatible change. This release is to be on par with semver.

**Full Changelog**: <https://github.com/sensson/puppet-powerdns/compare/v4.1.1...v5.0.0>

## v4.1.1 - 2024-02-15

### What's Changed

* Allow postgresql 10 module by @deric in <https://github.com/sensson/puppet-powerdns/pull/164>
* Puppet 8 support by @deric in <https://github.com/sensson/puppet-powerdns/pull/166>
* Pdk update & remove .ruby-version file by @deric in <https://github.com/sensson/puppet-powerdns/pull/165>

**Full Changelog**: <https://github.com/sensson/puppet-powerdns/compare/v4.1.0...v4.1.1>

## v4.1.0 - 2024-02-06

### What's Changed

* add type/provider for autoprimary by @trefzer in <https://github.com/sensson/puppet-powerdns/pull/162>
* Add the ability to install pdns and recursor with differents versions by @mouchymouchy in <https://github.com/sensson/puppet-powerdns/pull/163>

### New Contributors

* @mouchymouchy made their first contribution in <https://github.com/sensson/puppet-powerdns/pull/163>

**Full Changelog**: <https://github.com/sensson/puppet-powerdns/compare/v4.0.1...v4.1.0>

## v4.0.1 - 2023-09-07

### What's Changed

* Bugfix: fix deprecated use of postgresql_password() by @sircubbi in <https://github.com/sensson/puppet-powerdns/pull/161>

### New Contributors

* @sircubbi made their first contribution in <https://github.com/sensson/puppet-powerdns/pull/161>

**Full Changelog**: <https://github.com/sensson/puppet-powerdns/compare/v4.0.0...v4.0.1>

## v4.0.0 - 2023-08-24

### What's Changed

This version drops support for EOL operating systems and Ruby 2.6.

* Drop EoL module support  by @bastelfreak in <https://github.com/sensson/puppet-powerdns/pull/156>
* pdk: Update 2.5.0->3.0.0 by @bastelfreak in <https://github.com/sensson/puppet-powerdns/pull/154>
* puppetlabs/postgresql: Require 9.x by @bastelfreak in <https://github.com/sensson/puppet-powerdns/pull/157>
* puppetlabs/stdlib: Require 9.x  by @bastelfreak in <https://github.com/sensson/puppet-powerdns/pull/152>
* puppetlabs/mysql: Allow 15.x by @bastelfreak in <https://github.com/sensson/puppet-powerdns/pull/153>
* .fixtures.yml: Migrate to git by @bastelfreak in <https://github.com/sensson/puppet-powerdns/pull/151>
* puppet-strings: autofix by @bastelfreak in <https://github.com/sensson/puppet-powerdns/pull/155>
* puppet/epel: Allow 5.x by @bastelfreak in <https://github.com/sensson/puppet-powerdns/pull/158>
* Add Arch Linux support by @bastelfreak in <https://github.com/sensson/puppet-powerdns/pull/159>

**Full Changelog**: <https://github.com/sensson/puppet-powerdns/compare/v3.0.3...v4.0.0>

## v3.0.3 - 2023-05-27

### What's Changed

* Allow newer dependencies by @saz in <https://github.com/sensson/puppet-powerdns/pull/150>

**Full Changelog**: <https://github.com/sensson/puppet-powerdns/compare/v3.0.2...v3.0.3>

## v3.0.2 - 2023-04-01

### What's Changed

* chore: update metadata & readme for puppet 7 by @ju5t in <https://github.com/sensson/puppet-powerdns/pull/149>

**Full Changelog**: <https://github.com/sensson/puppet-powerdns/compare/v3.0.1...v3.0.2>

## v3.0.1 - 2023-04-01

This release ensures the changelog is updated at Puppet Forge.

**Full Changelog**: <https://github.com/sensson/puppet-powerdns/compare/v3.0.0...v3.0.1>

## v3.0.0 - 2023-03-31

### What's Changed

* Support Sensitive strings by @deric in <https://github.com/sensson/puppet-powerdns/pull/148>
* BREAKING: drop Puppet 6 support as this version is EOL since 28-02-2023.

**Full Changelog**: <https://github.com/sensson/puppet-powerdns/compare/v2.3.0...v3.0.0>

## 2.3.0 and onwards

Our changelog will be published on our [releases page](https://github.com/sensson/puppet-powerdns/releases).

## 2.2.2

Bumps PostgreSQL requirement.

## 2.2.1

Incorrect tag.

## 2.2.0

This release adds support for PowerDNS resources.

### Features

* Add support for PowerDNS resources.
* Support Rocky Linux
* Support PowerDNS 4.6

## 2.1.4

This release adds package_ensure to all backends.

## 2.1.3

This release updates the dependencies and adds support
for PowerDNS 4.5.

### Features

* Add support for PowerDNS 4.5.

## 2.1.2

### Summary

A number of dependency version bumps and a fix for the
sqlite schema on RHEL servers has been added. At the same
time, we're dropping the `develop` branch from this
repository as it confusing for a lot of people and
serves no real purpose here.

## 2.1.1

### Summary

Nothing was changed, but due to an incorrect merge
the data in 2.1.0 became invalid.

## 2.1.0

### Summary

This release adds preliminary support for FreeBSD and
also adds support for PowerDNS 4.4.

### Features

* Preliminary support for FreeBSD.
* Allow additional values to be empty in the config.

### Bugs

* Authoritative and recursor package depend on apt repo (#80)

## 2.0.0

### Summary

This release drops support for EOL operating systems and
Puppet 4. Puppet 5 is now the minimum requirement. It adds
support for Puppet 7.

CI has been switched from Travis CI to Github Actions.

### Features

* Support for Puppet 7

### Other

* Switched from the old stahnma/epel to puppet/epel
* Switched CI to Github Actions

## 1.7.2

### Summary

This release adds PowerDNS 4.3 support and supports CentOS 8.

### Features

* Update allowed puppetlabs/apt requirement to 7.6.0.
* Add support for PowerDNS 4.3
* Add support for CentOS 8

## 1.7.1

### Summary

This release updates stahnma/epel to 2.0.0. This is a first step towards
CentOS 8 support.

### Features

* Update stahnma/epel to 2.0.0.

## 1.7.0

### Summary

This release adds support for PowerDNS 4.2.

### Features

* Add support for PowerDNS 4.2
* Configure the database port in the MySQL-backend
* Dependencies have been updated

## 1.6.0

### Summary

This release adds support for Puppet 6 and includes Oracle Linux 7 in our
acceptance tests. We have dropped tests for Puppet 4.7 due to the required
Rubygem dependencies. We encourage you to upgrade to Puppet 5.10.

### Features

* Support for Puppet 6
* Support for Oracle Linux 7

## 1.5.0

### Summary

This release adds support for Ubuntu 18.04, SQLite backend and allows you to
override the EPEL-repository on RHEL-servers.

### Features

* Support for Ubuntu 18.04.
* Support for SQLite.
* Support for `custom_epel` setting.

### Bugs

* Correct Rubocop dependency and styling.
* Remove default Bind-backend on Debian systems.

## 1.4.0

### Summary

This adds support for LDAP as a backend for PowerDNS.

### Features

* Support for LDAP as backend.

### Bugs

* Remove duplicate packages and settings when `custom_repo` is `true`.
* Document duplicate declaration errors when using both the recursor and
* authoritative service.

## 1.3.0

### Summary

This completes support for PostgreSQL and adds Bind as backend for PowerDNS.

### Features

* Full support for PostgreSQL as backend.
* Support for Bind as backend.
* Support for Debian 9.

## 1.2.3

### Summary

This release reimplements the `$version` parameter.

### Bugs

* The `$version`-functionality was never implemented by accident.
* Update apt id to be a full fingerprint.

## 1.2.2

This release has no code changes. An incorrect file was added to the Forge
and this release is to correct that error.

## 1.2.1

This is a minor release which removes unused template files.

## 1.2.0

### Summary

PowerDNS 4.1 is now the default version. You can switch versions through a
newly introduced parameter `$version`. This will change the repositories to
the latest version but it will not update PowerDNS for you, nor does it make
any required database changes.

### Features

* Add version support. This also includes the EPEL-repository on RHEL.
* Use the MySQL database schema as provided by PowerDNS.

## 1.1.0

### Features

* Use Puppet 4 datatypes.
* Support for `backend_create_tables`, making database management optional.
* (Basic) Support for PostgreSQL.
* Support all RedHat flavours.
* Bump apt support to < 5.0.0

### Bugs

* Contain private subclasses
* Set `gmysql-host` when managing MySQL.
* Allow both String and Integer as value for `powerdns::config` values.

## 1.0.1

### Summary

This marks the long overdue stable release of the PowerDNS module. The 1.0.0
release was missing these release notes so we immediately released 1.0.1.

We have dropped support for Puppet 3 in this release.

### Features

* Default to Puppet 4.
* Support removing config with `ensure => absent`.
* Use Puppet 4 data types in `config.pp`.

### Bugs

* Rubocop updates caused tests to fail.
* `allow-notify-from` was not allowed to be empty.

## 0.0.12

### Summary

We have dropped Ruby 1.9.3 from our tests and added Rubocop coverage to
ensure we write decent code where possible.

### Features

* Rubocop coverage for all Ruby code in this module.

### Bugfixes

* The README wrongly mentioned listen-address instead of local-address

## 0.0.11

### Summary

This release officially drops support for Puppet 2.

#### Features

* Allow the `only-notify` PowerDNS configuration setting to be empty.
* Improved error messages on failure when setting configurations.

#### Bugfixes

* Added the recursor to our test suite.
* Update Ruby versions in our test suite.

## 0.0.10

### Summary

Version bump to update forge.puppet.com.

## 0.0.9

### Summary

This release adds 1 feature.

#### Features

* Added `enable` for the recursor and authoritative service

## 0.0.8

### Summary

This release adds 1 feature and solves 3 bugs.

#### Features

* Added support for `ensure` to the recursor and authoritative package

#### Bugfixes

* Make powerdns::config more specific
* Pin rake tests to simplecov-console to 0.3.1
* Only fail on `db_root_password` if `backend_install` is true

## 0.0.7

### Summary

This release adds support for Debian 8.

#### Features

* Added support for Debian 8

#### Bugfixes

* Only try to set config if the corresponding services are used
* Removed our default supermaster-query setting as it was causing issues on 4.x

## 0.0.6

### Summary

This release adds 3 features and solves 1 bug.

#### Features

* Added support for a custom supermaster-query
* Added support to disable the installation of PowerDNS packages
* Added support to disable the configuration of the PowerDNS repositories

#### Bugfixes

* Renamed authorative to authoritative according to the PowerDNS manual

## 0.0.5

### Summary

This release adds support for Ubuntu 16.04.

#### Features

* Added support for Ubuntu 16.04

## 0.0.4

### Summary

This release adds support for Ubuntu 14.04 and CentOS 6.

#### Features

* Added support for Ubuntu 14.04
* Added support for CentOS 6
* Improved the test suite and included support for Beaker

#### Bugfixes

* Made sure the repository is added before pdns-recursor is installed

## 0.0.3

### Summary

This release adds spec tests.

#### Features

* Added spec tests

#### Bugfixes

* Changed the root_home reference when creating database tables

## 0.0.2

### Summary

This release solves one bug.

#### Bugfixes

* Added a dependency on the pdns package when configuring MySQL

## 0.0.1

### Summary

Initial release.


\* *This Changelog was automatically generated by [github_changelog_generator](https://github.com/github-changelog-generator/github-changelog-generator)*
