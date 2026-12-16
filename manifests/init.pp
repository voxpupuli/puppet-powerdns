# @summary Manages powerdns authoritative server and recursor
#
# @param authoritative_package_name
#   Name of the authoritative server package
# @param authoritative_package_ensure
#   Authoritative server ensure property. Backend and SQLite packages use
#   `present`, `latest` or `absent` from this value, and `installed` otherwise,
#   because their versions are independent of the authoritative server version.
# @param authoritative_extra_packages
#   Extra packages to install with the authoritative server
# @param authoritative_extra_packages_ensure
#   Authoritative server extra packages ensure property
# @param authoritative_service_name
#   Authoritative server service name
# @param authoritative_configdir
#   Authoritative config directory path
# @param authoritative_config
#   Authoritative config file path
# @param authoritative_version
#   Authoritative server version
# @param db_file
#   Path of the SQLite database file
#   The direct parent directory will be managed by this module
# @param mysql_schema_file
#   MySQL database schema file path
# @param pgsql_schema_file
#   PostgreSQL database schema file path
# @param sqlite_schema_file
#   SQLite database schema file path
# @param recursor_package_name
#   Recursor package name
# @param recursor_package_ensure
#   Recursor package ensure property
# @param recursor_service_name
#   Recursor service name
# @param recursor_configdir
#   Recursor config directory path
# @param recursor_config
#   Recursor config file path
# @param recursor_config_data
#   Recursor configuration settings. Merged with and takes precedence over the
#   `powerdns::recursor::config` Hiera value. With the YAML format this is a
#   nested settings hash. With the legacy INI format each entry uses the
#   `powerdns::config` attributes (`setting`, `value`, `ensure`, `type`).
# @param recursor_user
#   Under which user recursor is running
# @param recursor_group
#   Under which group recursor is running
# @param recursor_file_owner
#   Owner of recursor config files
# @param recursor_file_group
#   Group of recursor config files
# @param recursor_version
#   Recursor version. Recursor versions `5.2` and newer use the YAML
#   configuration format, older versions use the legacy INI format.
# @param recursor_use_yaml
#   Force the recursor configuration format. Defaults to `undef`, which uses
#   YAML for recursor `5.2` and newer and the legacy INI format for older
#   versions. Set to `false` to force INI (only supported by Recursor versions
#   older than `5.2`) or `true` to force YAML on `5.1`. Recursor `5.0` only
#   reads YAML from `recursor.yml`, so set `powerdns::recursor_config` to a
#   `.yml` path there.
# @param sqlite_package_name
#   SQLite package name to install, if required
# @param mysql_backend_package_name
#   Authoritative server mysql backend package name
# @param ldap_backend_package_name
#   Authoritative server ldap backend package name
# @param pgsql_backend_package_name
#   Authoritative server postgresql backend package name
# @param sqlite_backend_package_name
#   Authoritative server sqlite backend package name
# @param lmdb_backend_package_name
#   Authoritative server lmdb backend package name
# @param remote_backend_package_name
#   Authoritative server remote backend package name
# @param pipe_backend_package_name
#   Authoritative server pipe backend package name
# @param mysql_charset
#   The charecter set for the MySQL database
# @param mysql_collate
#   The collation for the MySQL database
# @param authoritative
#   Whether or not this module will manage the authoritative server
# @param recursor
#   Whether or not this module will manage the recursor
# @param backend
#   Which backend should the authoritative server use
# @param backend_install
#   If you set this to true it will try to install a database backend
#   for you. This requires `db_root_password`
# @param backend_create_tables
#   Whether or not backend tables should be created
# @param db_root_password
#   If you set `backend_install` to true you are asked top specify a root
#   password for your database
# @param db_username
#   Backend database username
# @param db_password
#   Backend database password
# @param db_name
#   Backend database name
# @param db_host
#   Backend database host
# @param db_port
#   Database port to use
# @param require_db_password
#   Whether or not db_password must be set
# @param ldap_host
#   LDAP server to connect to
# @param ldap_basedn
#   LDAP base DN
# @param ldap_method
#   LDAP method to use
# @param ldap_binddn
#   LDAP object to authenticate against
# @param ldap_secret
#   LDAP password of the binddn object
# @param lmdb_filename
#   Filename for the lmdb database
# @param lmdb_schema_version
#   Maximum allowed schema version to run on this DB. If a lower version is found, auto update is performed
# @param lmdb_shards
#   Records database will be split into this number of shards
# @param lmdb_sync_mode
#   Sync mode for LMDB. One of 'nosync', 'sync', 'nometasync', 'mapasync'
# @param custom_repo
#   Don't manage the PowerDNS repo with this module
# @param custom_epel
#   Don't manage the EPEL repo with this module
# @param forward_zones
#   Configures recursor forward_zones
# @param autoprimaries
#   Hash of autoprimaries the ensurce (with resource powerdns_autoprimary)
# @param purge_autoprimaries
#   Set this to true if you like to purge all autoprimaries not managed with puppet
# @param authoritative_user
#   Under which user the authoritative server is running
# @param authoritative_group
#   Under which group the authoritative server is running
# @param authoritative_file_owner
#   Owner of authoritative config files
# @param authoritative_file_group
#   Group of authoritative config files
# @param manage_config_service_user
#   Whether to manage the `setuid` and `setgid` settings of the authoritative
#   server and the recursor. Set to `false` to leave the user and group that
#   PowerDNS started with unchanged when the configuration does not set them.
# @param authoritative_purge_configdir
#   Whether to purge unmanaged files from the authoritative server's `pdns.d`
#   configuration directory
# @param recursor_purge_configdir
#   Whether to purge unmanaged files from the recursor's `recursor.d`
#   configuration directory
#
class powerdns (
  String[1] $authoritative_package_name,
  String[1] $authoritative_package_ensure,
  Optional[Array[String[1]]] $authoritative_extra_packages,
  String[1] $authoritative_extra_packages_ensure,
  String[1] $authoritative_service_name,
  Stdlib::Absolutepath $authoritative_configdir,
  Stdlib::Absolutepath $authoritative_config,
  Pattern[/[45]\.[0-9]+/] $authoritative_version,
  Stdlib::Absolutepath $db_file,
  Stdlib::Absolutepath $mysql_schema_file,
  Stdlib::Absolutepath $pgsql_schema_file,
  Stdlib::Absolutepath $sqlite_schema_file,
  String[1] $recursor_package_name,
  String[1] $recursor_package_ensure,
  String[1] $recursor_service_name,
  Stdlib::Absolutepath $recursor_configdir,
  Stdlib::Absolutepath $recursor_config,
  String[1] $recursor_user,
  String[1] $recursor_group,
  String[1] $recursor_file_owner,
  String[1] $recursor_file_group,
  Pattern[/[4,5]\.[0-9]+/] $recursor_version,
  String[1] $sqlite_package_name,
  String[1] $authoritative_user,
  String[1] $authoritative_group,
  Optional[String[1]] $mysql_backend_package_name = undef,
  Optional[String[1]] $ldap_backend_package_name = undef,
  Optional[String[1]] $pgsql_backend_package_name = undef,
  Optional[String[1]] $sqlite_backend_package_name = undef,
  Optional[String[1]] $lmdb_backend_package_name = undef,
  Optional[String[1]] $remote_backend_package_name = undef,
  Optional[String[1]] $pipe_backend_package_name = undef,
  Optional[String[1]] $mysql_charset = undef,
  Optional[String[1]] $mysql_collate = undef,
  Boolean $authoritative = true,
  Boolean $recursor = false,
  Optional[Boolean] $recursor_use_yaml = undef,
  Optional[Stdlib::Absolutepath] $recursor_local_config_file = undef,
  Optional[Hash] $recursor_local_config = undef,
  Hash $recursor_config_data = {},
  Powerdns::Backends $backend = 'mysql',
  Boolean $backend_install = true,
  Boolean $backend_create_tables = true,
  Powerdns::Secret $db_root_password = undef,
  String[1] $db_username = 'powerdns',
  Powerdns::Secret $db_password = undef,
  String[1] $db_name = 'powerdns',
  Stdlib::Host $db_host = 'localhost',
  Stdlib::Port $db_port = 3306,
  Boolean $require_db_password = true,
  String[1] $ldap_host = 'ldap://localhost/',
  Optional[String[1]] $ldap_basedn = undef,
  Powerdns::LdapMethod $ldap_method = 'strict',
  Optional[String[1]] $ldap_binddn = undef,
  Powerdns::Secret $ldap_secret = undef,
  Stdlib::Absolutepath $lmdb_filename = '/var/lib/powerdns/pdns.lmdb',
  Optional[Integer] $lmdb_schema_version = undef,
  Optional[Integer] $lmdb_shards = undef,
  Powerdns::LmdbSyncMode $lmdb_sync_mode = undef,
  Boolean $custom_repo = false,
  Boolean $custom_epel = false,
  Optional[Variant[Hash,Tuple]] $forward_zones = undef,
  Powerdns::Autoprimaries $autoprimaries = {},
  Boolean $purge_autoprimaries = false,
  String[1] $authoritative_file_owner = 'root',
  String[1] $authoritative_file_group = $authoritative_group,
  Boolean $manage_config_service_user = true,
  Boolean $authoritative_purge_configdir = true,
  Boolean $recursor_purge_configdir = true,
) {
  # Backend and SQLite packages have versions independent of the authoritative
  # server, so they must not inherit a pinned version.
  $authoritative_additional_packages_ensure = $authoritative_package_ensure ? {
    'present' => 'present',
    'latest'  => 'latest',
    'absent'  => 'absent',
    default   => 'installed',
  }

  # Do some additional checks. In certain cases, some parameters are no longer optional.
  if $authoritative {
    if $require_db_password and !($powerdns::backend in ['bind', 'ldap', 'sqlite', 'lmdb', 'remote', 'pipe']) {
      assert_type(Variant[String[1], Sensitive[String[1]]], $db_password) |$expected, $actual| {
        fail("'db_password' must be a non-empty string when 'authoritative' == true")
      }
      if $backend_install {
        assert_type(Variant[String[1], Sensitive[String[1]]], $db_root_password) |$expected, $actual| {
          fail("'db_root_password' must be a non-empty string when 'backend_install' == true")
        }
      }
    }
  }

  # Include the required classes
  unless $custom_repo {
    contain powerdns::repo
  }

  if $authoritative {
    contain powerdns::authoritative

    # Set up Hiera. Even though it's not necessary to explicitly set $type for the authoritative
    # config, it is added for clarity.
    $powerdns_auth_config = lookup('powerdns::auth::config', Hash, 'deep', {})
    $powerdns_auth_settings = $powerdns_auth_config.map |$title, $data| {
      $data['setting'] ? { undef => $title, default => $data['setting'] }
    }
    $powerdns_auth_defaults = {
      'setuid-auth' => { 'setting' => 'setuid', 'value' => $authoritative_user },
      'setgid-auth' => { 'setting' => 'setgid', 'value' => $authoritative_group },
    }
    $powerdns_auth_defaults_real = $powerdns_auth_defaults.filter |$title, $data| {
      !($data['setting'] in $powerdns_auth_settings)
    }
    $powerdns_auth_service_user = $manage_config_service_user ? { true => $powerdns_auth_defaults_real, false => {} }
    $powerdns_auth_config_real = deep_merge($powerdns_auth_service_user, $powerdns_auth_config)
    $powerdns_auth_config_real.each |$conf_title, $data| {
      powerdns::config { $conf_title:
        * => { 'type' => 'authoritative' } + $data,
      }
    }
  }

  # Recursor >= 5.2 expects a YAML configuration file by default. Older
  # releases keep using the legacy INI format unless YAML is explicitly
  # requested.
  $recursor_use_yaml_real = $recursor_use_yaml == undef ? {
    true  => versioncmp($recursor_version, '5.2') >= 0,
    false => $recursor_use_yaml,
  }

  if $recursor {
    contain powerdns::recursor

    # old config format
    unless $recursor_use_yaml_real {
      $recursor_config_data.each |$conf_title, $data| {
        unless $data =~ Hash {
          fail("powerdns::recursor_config_data entry '${conf_title}' must be a Hash with powerdns::config attributes (setting, value, ensure, type) for the legacy INI format")
        }
        $invalid_keys = $data.keys - ['setting', 'value', 'ensure', 'type']
        unless empty($invalid_keys) {
          fail("powerdns::recursor_config_data entry '${conf_title}' has unsupported keys for the legacy INI format: ${invalid_keys.join(', ')}. Use the powerdns::config hash shape (setting, value, ensure, type)")
        }
      }
      $powerdns_recursor_config = deep_merge(
        lookup('powerdns::recursor::config', Hash, undef, {}),
        $recursor_config_data,
      )
      $powerdns_recursor_settings = $powerdns_recursor_config.map |$title, $data| {
        $data['setting'] ? { undef => $title, default => $data['setting'] }
      }
      $powerdns_recursor_defaults = {
        'setuid-recursor' => { 'setting' => 'setuid', 'value' => $recursor_user },
        'setgid-recursor' => { 'setting' => 'setgid', 'value' => $recursor_group },
      }
      $powerdns_recursor_defaults_real = $powerdns_recursor_defaults.filter |$title, $data| {
        !($data['setting'] in $powerdns_recursor_settings)
      }
      $powerdns_recursor_service_user = $manage_config_service_user ? { true => $powerdns_recursor_defaults_real, false => {} }
      $powerdns_recursor_config_real = deep_merge($powerdns_recursor_service_user, $powerdns_recursor_config)
      $powerdns_recursor_config_real.each| $conf_title, $data| {
        powerdns::config { $conf_title:
          * => { 'type' => 'recursor' } + $data,
        }
      }
    }
  }

  if $purge_autoprimaries {
    resources { 'powerdns_autoprimary':
      purge => true,
    }
  }
  $autoprimaries.each |$primary, $data| {
    powerdns_autoprimary { $primary:
      * => $data,
    }
  }
}
