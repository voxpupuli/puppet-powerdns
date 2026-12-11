# remote backend for powerdns
class powerdns::backends::remote inherits powerdns {
  if $facts['os']['family'] == 'Debian' {
    # The pdns-server package from the Debian APT repo automatically installs the bind
    # backend package which we do not want when using another backend such as remote.
    package { 'pdns-backend-bind':
      ensure  => purged,
      require => Package[$powerdns::authoritative_package_name],
    }
    
    # Remove the default simplebind configuration as we prefer to manage PowerDNS
    # consistently across all operating systems. This file is added to Debian
    # based systems due to Debian's policies.
    file { "${powerdns::authoritative_configdir}/pdns.d/pdns.simplebind.conf":
      ensure  => absent,
      require => Package[$powerdns::authoritative_package_name],
    }
  }

  # Connection details (e.g. remote-connection-string) are managed via powerdns::config.
  powerdns::config { 'launch':
    ensure  => present,
    setting => 'launch',
    value   => 'remote',
    type    => 'authoritative',
  }

  if $powerdns::remote_backend_package_name {
    package { $powerdns::remote_backend_package_name:
      ensure  => $powerdns::authoritative_additional_packages_ensure,
      before  => Service['pdns'],
      require => Package[$powerdns::authoritative_package_name],
    }
  }

  if $powerdns::backend_install {
    fail('backend_install is not supported with remote')
  }

  if $powerdns::backend_create_tables {
    fail('backend_create_tables is not supported with remote')
  }
}
