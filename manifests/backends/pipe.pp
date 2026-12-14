# pipe backend for powerdns
class powerdns::backends::pipe inherits powerdns {
  if $facts['os']['family'] == 'Debian' {
    # The pdns-server package from the Debian APT repo automatically installs the bind
    # backend package which we do not want when using another backend such as pipe.
    package { 'pdns-backend-bind':
      ensure  => purged,
      require => Package[$powerdns::authoritative_package_name],
    }
  }

  # pipe-command (and related settings) are managed via powerdns::config.
  powerdns::config { 'launch':
    ensure  => present,
    setting => 'launch',
    value   => 'pipe',
    type    => 'authoritative',
  }

  if $powerdns::pipe_backend_package_name {
    package { $powerdns::pipe_backend_package_name:
      ensure  => $powerdns::authoritative_additional_packages_ensure,
      before  => Service['pdns'],
      require => Package[$powerdns::authoritative_package_name],
    }
  }

  if $powerdns::backend_install {
    fail('backend_install is not supported with pipe')
  }

  if $powerdns::backend_create_tables {
    fail('backend_create_tables is not supported with pipe')
  }
}
