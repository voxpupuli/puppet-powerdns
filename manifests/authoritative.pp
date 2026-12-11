# powerdns::authoritative
#
class powerdns::authoritative inherits powerdns {
  # install the powerdns package
  package { $powerdns::authoritative_package_name:
    ensure => $powerdns::authoritative_package_ensure,
  }

  stdlib::ensure_packages($powerdns::authoritative_extra_packages, { 'ensure' => $powerdns::authoritative_extra_packages_ensure })

  # Manage the configuration snippets directory and optionally remove files that
  # are not managed by Puppet.
  file { "${powerdns::authoritative_configdir}/pdns.d":
    ensure  => 'directory',
    owner   => $powerdns::authoritative_file_owner,
    group   => $powerdns::authoritative_file_group,
    recurse => $powerdns::authoritative_purge_configdir,
    purge   => $powerdns::authoritative_purge_configdir,
    force   => true,
    require => Package[$powerdns::authoritative_package_name],
    notify  => Service['pdns'],
  }

  include "powerdns::backends::${powerdns::backend}"

  file { $powerdns::authoritative_config:
    ensure  => 'file',
    owner   => $powerdns::authoritative_file_owner,
    group   => $powerdns::authoritative_file_group,
    mode    => '0640',
    require => Package[$powerdns::authoritative_package_name],
  }

  service { 'pdns':
    ensure  => running,
    name    => $powerdns::authoritative_service_name,
    enable  => true,
    require => File[$powerdns::authoritative_config],
  }
}
