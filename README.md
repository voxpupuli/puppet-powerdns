# PowerDNS

[![Build Status](https://github.com/voxpupuli/puppet-powerdns/workflows/CI/badge.svg)](https://github.com/voxpupuli/puppet-powerdns/actions) [![Puppet Forge](https://img.shields.io/puppetforge/v/voxpupuli/powerdns.svg?maxAge=2592000&style=plastic)](https://forge.puppet.com/voxpupuli/powerdns)

This module can be used to configure both the PowerDNS recursor and authoritative server.

## Examples

### Installation and configuration

This will install the authoritative PowerDNS server which includes the
MySQL server and the management of the database and its tables. This is
the bare minimum.

```puppet
class { 'powerdns':
  db_password      => 's0m4r4nd0mp4ssw0rd',
  db_root_password => 'v3rys3c4r3',
}
```

If you want to install both the recursor and the authoritative server on the
same node it is recommended to have the services listen on their own IP
address. The example below needs to be adjusted to use the IP addresses of your
server.

```puppet
powerdns::config { 'authoritative-local-address':
  type    => 'authoritative',
  setting => 'local-address',
  value   => '127.0.0.1',
}
class { 'powerdns':
  db_password      => 's0m4r4nd0mp4ssw0rd',
  db_root_password => 'v3rys3c4r3',
  recursor         => true,
}
```

The recursor settings use the format described below, so its listen address is
configured as a YAML setting (for example in Hiera):

```yaml
powerdns::recursor::config:
  incoming:
    listen:
      - 127.0.0.2:53
```

The same settings can be passed directly to the `powerdns` class with the
`recursor_config_data` parameter:

```puppet
class { 'powerdns':
  db_password          => 's0m4r4nd0mp4ssw0rd',
  db_root_password     => 'v3rys3c4r3',
  recursor             => true,
  recursor_config_data => {
    incoming => {
      listen => ['127.0.0.2:53'],
    },
  },
}
```

With the legacy INI format, `recursor_config_data` uses the
`powerdns::config` shape instead of nested settings
(`title => { setting => ..., value => ... }`), the same shape as the
`powerdns::recursor::config` Hiera value described below.

### Recursor configuration format

The recursor configuration format is selected automatically from
`powerdns::recursor_version` (default: `5.4`):

* Recursor `5.2` and newer use the YAML format.
* Recursor versions older than `5.2` use the legacy INI format. These versions
  are end-of-life upstream.

The format can be forced with `powerdns::recursor_use_yaml` (`undef` by default
selects it by version, `true` forces YAML, `false` forces INI). This is only
useful for Recursor `5.1`, which supports both formats. Recursor `5.0` supports
YAML only in a `recursor.yml` file, so `powerdns::recursor_config` has to be
set to a `.yml` path there. Older versions only support INI and `5.2` and newer
require YAML.

With the YAML format settings are passed as a nested hash:

```yaml
powerdns::recursor::config:
  dnssec:
    validation: 'off'
  incoming:
    allow_from:
      - 0.0.0.0/0
    distributor_threads: 1
    listen:
      - 0.0.0.0:53
```

For Recursor versions older than `5.2`, the legacy INI format is used and
settings are passed as `powerdns::config` resources (via Hiera through
`powerdns::recursor::config`):

```yaml
powerdns::recursor_version: '5.1'
powerdns::recursor::config:
  local-address-recursor:
    setting: 'local-address'
    value: '127.0.0.2'
```

An existing INI configuration can be converted with:

```console
$ rec_control show-yaml path/to/recursor.conf
```

For detailed changes in syntax see [the official documentation](https://doc.powerdns.com/recursor/appendices/yamlconversion.html).

### Recursor forward zones

Multiple forward zones can be configured using `powerdns::forward_zones`.

```puppet
class { 'powerdns':
  recursor      => true,
  authoritative => false,
}
```

The configuration will be serialized into the `forward_zones_file` config file.

With the YAML format (default) a list of zone entries is expected:

```yaml
powerdns::forward_zones:
  - zone: example.com
    forwarders:
      - 10.0.0.1
  - zone: '.'
    forwarders:
      - 1.1.1.1
      - 8.8.8.8
      - 8.8.4.4
    recurse: true
```

For the legacy INI format, the hash form is used:

```yaml
powerdns::forward_zones:
  'example.com': 10.0.0.1
  'foo': 192.168.1.1
   # recurse queries
  '+.': 1.1.1.1;8.8.8.8;8.8.4.4
```

### Backends

The default backend is MySQL. It also comes with support for PostgreSQL, Bind,
LDAP, SQLite, LMDB, remote and pipe.

If you don't specify the backend, it assumes you will use MySQL.

```puppet
class { 'powerdns':
  backend     => 'mysql',
  db_password => 's0m4r4nd0mp4ssw0rd',
}
```

To use PostgreSQL set `backend` to `postgresql`.

```puppet
class { 'powerdns':
  backend     => 'postgresql',
  db_password => 's0m4r4nd0mp4ssw0rd',
}
```

To use Bind set `backend` to `bind`. For example:

```puppet
class { 'powerdns':
  backend => 'bind',
}
```

To use LDAP, set `backend` to `ldap`. For example:

```puppet
class { 'powerdns':
  backend => 'ldap',
}
```

To use SQLite set `backend` to `sqlite`. For example:

```puppet
class { 'powerdns':
  backend => 'sqlite',
  db_file => '/opt/powerdns.sqlite3',
}
```

To use LMDB, set `backend` to `lmdb`. For example:

```puppet
class { 'powerdns':
  backend => 'lmdb',
}
```

To use the remote backend set `backend` to `remote`. Set connection details
with `powerdns::config`, for example:

```puppet
class { 'powerdns':
  backend => 'remote',
}

powerdns::config { 'remote-connection-string':
  type    => 'authoritative',
  setting => 'remote-connection-string',
  value   => 'http:url=http://127.0.0.1:8080/dns,post,post_json',
}
```

To use the pipe backend set `backend` to `pipe`. Set `pipe-command` with
`powerdns::config`, for example:

```puppet
class { 'powerdns':
  backend => 'pipe',
}

powerdns::config { 'pipe-command':
  type    => 'authoritative',
  setting => 'pipe-command',
  value   => '/usr/local/bin/backend.py',
}
```

### Manage zones with this module

With this module you can manage zones if you use a backend that can do so
(e.g. SQLite, PostgreSQL or MySQL).

You can add a zone `example.org` by using:

```puppet
powerdns_zone { 'example.org': }
```

This adds the zone and manages its records through Puppet: records not defined
in Puppet are deleted and an SOA record is generated. To only ensure the zone
exists without managing records, set `manage_records` to false (and do not add
any `powerdns_record` resources for this zone):

```puppet
powerdns_zone { 'example.org':
  manage_records => false,
}
```

To adjust the generated SOA record, use the `soa_*` parameters documented in
the `powerdns_zone` resource.

Zone records can be managed with the `powerdns_record` resource. This example
adds NS, A and AAAA records:

```puppet
powerdns_record { 'nameserver1':
  target_zone => 'example.org',
  rname       => '.',  # a dot takes the target_zone only as rname
  rtype       => 'NS',
  rttl        => '4242',
  rcontent    => 'ns1.example.org.' # pay attention to the dot at the end!
}
powerdns_record { 'ns1.example.org':
  rcontent => '127.0.0.1',
}
powerdns_record { 'ipv6-ns1.example.org':
  target_zone => 'example.org',
  rname       => 'ns1',  # for the full record, the target_zone will be amended
  rtype       => 'AAAA',
  rcontent    => '::1',
}
powerdns_record { 'www-server':
  target_zone => 'example.org',
  rname       => 'www',
  rcontent    => '127.0.0.1'
}
```

Note: if the target zone is not managed with a `powerdns_zone` resource,
`powerdns_record` does not change anything.

### Manage autoprimaries (automatic provisioning of secondaries)

It's possible to manage the autoprimaries with Puppet. For a description of the
autoprimary functionality in PowerDNS see the [PowerDNS
manual](https://doc.powerdns.com/authoritative/modes-of-operation.html#autoprimary-automatic-provisioning-of-secondaries).
The autoprimaries are set with the `powerdns_autoprimary` resource. This
example adds the primary 1.2.3.4 named ns1.example.org with the account `test`:

```puppet
powerdns_autoprimary { '1.2.3.4@ns1.example.org':
  ensure  => 'present',
  account => 'test',
}
```

As an alternative, you can set the `autoprimaries` parameter of the `powerdns`
class to achieve the same (e.g. if you use Hiera).

For removal of an autoprimary set `ensure` to `absent`, or set the
`purge_autoprimaries` parameter of the `powerdns` class to true, which will
remove all autoprimaries that are not present in the Puppet manifest.

### Manage settings

Authoritative server settings, and recursor settings when using the legacy INI
format, can be managed with `powerdns::config`. Depending on the backend, we
set a few configuration settings by default. All other variables can be changed
as follows:

```puppet
powerdns::config { 'api':
  ensure  => present,
  setting => 'api',
  value   => 'yes',
  type    => 'authoritative',
}
```

### Privilege dropping

PowerDNS keeps its process user and group unless its configuration sets
`setuid` and `setgid`. Upstream PowerDNS leaves both empty. A service that
starts as root therefore keeps running as root when the config file has
neither line. Some distributions start the service as an unprivileged user
instead, for example Debian's systemd unit uses `User=pdns` and `Group=pdns`.

This module sets both by default:

- `setuid` and `setgid` for the authoritative server use
  `powerdns::authoritative_user` and `powerdns::authoritative_group`.
- `setuid` and `setgid` for the recursor use `powerdns::recursor_user` and
  `powerdns::recursor_group`.

These parameters have defaults, so not setting them does not disable this
behavior.

Set `powerdns::manage_config_service_user: false` to stop managing both settings.
PowerDNS then keeps the user and group it started with when the config file
does not already set them. Do this only when you intentionally want that.

For the authoritative server and the legacy recursor INI format, the defaults
are declared as `setuid-auth`/`setgid-auth` and
`setuid-recursor`/`setgid-recursor`. Override those keys in
`powerdns::auth::config` or `powerdns::recursor::config`, and do not declare a
second resource for the same setting.

With the recursor YAML format, `powerdns::recursor::config` is a plain hash.
Override the settings directly:

```yaml
powerdns::recursor::config:
  recursor:
    setuid: my-user
    setgid: my-group
```

### Purging configuration snippets

By default the module purges files from the authoritative server's `pdns.d`
directory and from the recursor's `recursor.d` directory that are not managed
by Puppet. This prevents stale configuration snippets from staying behind.

Set the `authoritative_purge_configdir` or `recursor_purge_configdir`
parameters to `false` to keep unmanaged files in those directories.

### Hiera

This module supports Hiera and looks up configuration data. An example can be
found below:

```yaml
powerdns::db_root_password: 's0m4r4nd0mp4ssw0rd'
powerdns::db_username: 'powerdns'
powerdns::db_password: 's0m4r4nd0mp4ssw0rd'
powerdns::recursor: true
powerdns::recursor_package_ensure: 'latest'
powerdns::authoritative_package_ensure: 'latest'

powerdns::auth::config:
  gmysql-dnssec:
    value: ''
  local-address:
    value: '127.0.0.1'
  api:
    value: 'yes'
```

#### Prevent duplicate declaration

`powerdns::auth::config` and `powerdns::recursor::config` in the legacy INI
format both create `powerdns::config` resources. In this example we configure
`local-address` to `127.0.0.1`. If you also run a recursor with the legacy INI
format on the same server and you would like to configure `local-address` too,
you need to set `setting` and change the name of the parameter in Hiera to a
unique value.

For example:

```yaml
powerdns::auth::config:
  local-address-auth:
    setting: 'local-address'
    value: '127.0.0.1'
powerdns::recursor::config:
  local-address-recursor:
    setting: 'local-address'
    value: '127.0.0.2'
```

With the YAML format the recursor configuration is a plain hash and does not
create resources, so no unique keys are required:

```yaml
powerdns::recursor::config:
  incoming:
    listen:
      - 127.0.0.2:53
```

For the legacy format the same approach applies to any other setting that is
shared between the recursor and the authoritative server.
