# @summary powerdns recursor
#
# @param forward_zones
#   Forward zones. With the YAML configuration format a list of zone entries is
#   expected, the legacy INI format uses a hash of zone => dns servers pairs.
# @param config recursor config (will be converted to YAML)
#   when the YAML configuration format is used (default for recursor `5.2`
#   and newer)
# @see https://doc.powerdns.com/recursor/yamlsettings.html
# @param forward_zones_file filename (without extension)
# @param include Key as filename and its contents as value. Only used with the
#   YAML configuration format.
#
class powerdns::recursor (
  Optional[Variant[Hash,Tuple]] $forward_zones = $powerdns::forward_zones,
  Hash $config = {},
  String $forward_zones_file = 'forward_zones',
  Stdlib::Absolutepath $config_includedir = "${powerdns::recursor_configdir}/recursor.d",
  Hash $include = {},
) inherits powerdns {
  package { $powerdns::recursor_package_name:
    ensure => $powerdns::recursor_package_ensure,
  }

  # Manage the configuration snippets directory for both the YAML and the
  # legacy INI configuration format and optionally remove files that are not
  # managed by Puppet.
  file { $config_includedir:
    ensure  => directory,
    owner   => $powerdns::recursor_file_owner,
    group   => $powerdns::recursor_file_group,
    recurse => $powerdns::recursor_purge_configdir,
    purge   => $powerdns::recursor_purge_configdir,
    force   => true,
    require => Package[$powerdns::recursor_package_name],
    notify  => Service['pdns-recursor'],
  }

  $config_effective = deep_merge($config, $powerdns::recursor_config_data)

  if $powerdns::recursor_use_yaml_real {
    $zone_config = "${powerdns::recursor_configdir}/${forward_zones_file}.yml"
    ## Use New YAML based configuration
    $forward_block = empty($forward_zones) ? {
      true  => {},
      false => { 'forward_zones_file' => $zone_config },
    }

    $service_user = $powerdns::manage_config_service_user ? {
      true  => {
        'setuid' => $powerdns::recursor_user,
        'setgid' => $powerdns::recursor_group,
      },
      false => {},
    }
    $recursor_config = deep_merge({
      'recursor' => {
        'include_dir' => $config_includedir,
      } + $forward_block + $service_user,
    }, $config_effective)

    file { $zone_config:
      ensure  => file,
      owner   => $powerdns::recursor_file_owner,
      group   => $powerdns::recursor_file_group,
      content => stdlib::to_yaml($forward_zones),
      require => Package[$powerdns::recursor_package_name],
      notify  => Service['pdns-recursor'],
    }

    file { $powerdns::recursor_config:
      ensure  => file,
      owner   => $powerdns::recursor_file_owner,
      group   => $powerdns::recursor_file_group,
      content => stdlib::to_yaml($recursor_config),
      require => Package[$powerdns::recursor_package_name],
      notify  => Service['pdns-recursor'],
    }

    $include.each |String $filename, Hash $content| {
      file { "${config_includedir}/${filename}":
        ensure  => file,
        owner   => $powerdns::recursor_file_owner,
        group   => $powerdns::recursor_file_group,
        content => stdlib::to_yaml($content),
        require => Package[$powerdns::recursor_package_name],
        notify  => Service['pdns-recursor'],
      }
    }
  } else {
    ## Use Old INI based configuration
    $zone_config = "${powerdns::recursor_configdir}/${forward_zones_file}.conf"

    file { $powerdns::recursor_config:
      ensure  => file,
      owner   => $powerdns::recursor_file_owner,
      group   => $powerdns::recursor_file_group,
      require => Package[$powerdns::recursor_package_name],
    }

    # Add the include directory unless it is already configured through the
    # recursor config data, so a user-provided setting is not declared twice.
    $include_dir_configured = $config_effective.any |$conf_title, $data| {
      $conf_title == 'include-dir' or ($data =~ Hash and $data['setting'] == 'include-dir')
    }
    unless $include_dir_configured {
      powerdns::config { 'include-dir':
        value => $config_includedir,
        type  => 'recursor',
      }
    }

    if !empty($forward_zones) {
      file { $zone_config:
        ensure  => file,
        owner   => $powerdns::recursor_file_owner,
        group   => $powerdns::recursor_file_group,
        content => template('powerdns/forward_zones.conf.erb'),
        notify  => Service['pdns-recursor'],
      }

      powerdns::config { 'forward-zones-file':
        value => $zone_config,
        type  => 'recursor',
      }
    }
  }
  service { 'pdns-recursor':
    ensure  => running,
    name    => $powerdns::recursor_service_name,
    enable  => true,
    require => Package[$powerdns::recursor_package_name],
  }
}
