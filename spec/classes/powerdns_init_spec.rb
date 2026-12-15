# frozen_string_literal: true

override_facts = {
  root_home: '/root',
  service_provider: 'systemd',
}

require 'spec_helper'
describe 'powerdns', type: :class do
  context 'supported operating systems' do
    on_supported_os.each do |os, facts|
      context "on #{os}" do
        let(:facts) do
          facts.merge(override_facts)
        end

        let(:authoritative_service) do
          if facts[:os]['name'] == 'Archlinux'
            { user: 'powerdns', group: 'powerdns' }
          else
            { user: 'pdns', group: 'pdns' }
          end
        end

        let(:recursor_service) do
          if %w[Archlinux RedHat].include?(facts[:os]['family'])
            { user: 'pdns-recursor', group: 'pdns-recursor' }
          else
            { user: 'pdns', group: 'pdns' }
          end
        end

        case facts[:os]['family']
        when 'RedHat'
          authoritative_package_name = 'pdns'
          authoritative_service_name = 'pdns'
          authoritative_config = '/etc/pdns/pdns.conf'
          mysql_schema_file = '/usr/share/doc/pdns-backend-mysql/schema.mysql.sql'
          pgsql_schema_file = '/usr/share/doc/pdns-backend-postgresql/schema.pgsql.sql'
          sqlite_schema_file = '/usr/share/doc/pdns-backend-sqlite/schema.sqlite3.sql'
          pgsql_backend_package_name = 'pdns-backend-postgresql'
          sqlite_backend_package_name = 'pdns-backend-sqlite'
          sqlite_binary_package_name = 'sqlite'
          recursor_package_name = 'pdns-recursor'
          recursor_service_name = 'pdns-recursor'
          recursor_dir = '/etc/pdns-recursor'
        when 'Debian'
          authoritative_package_name = 'pdns-server'
          authoritative_service_name = 'pdns'
          authoritative_config = '/etc/powerdns/pdns.conf'
          mysql_schema_file = '/usr/share/doc/pdns-backend-mysql/schema.mysql.sql'
          pgsql_backend_package_name = 'pdns-backend-pgsql'
          pgsql_schema_file = '/usr/share/doc/pdns-backend-pgsql/schema.pgsql.sql'
          sqlite_backend_package_name = 'pdns-backend-sqlite3'
          sqlite_schema_file = '/usr/share/doc/pdns-backend-sqlite3/schema.sqlite3.sql'
          sqlite_binary_package_name = 'sqlite3'
          recursor_package_name = 'pdns-recursor'
          recursor_service_name = 'pdns-recursor'
          recursor_dir = '/etc/powerdns'
        when 'Archlinux'
          authoritative_package_name = 'powerdns'
          authoritative_service_name = 'pdns'
          authoritative_config = '/etc/powerdns/pdns.conf'
          mysql_schema_file = '/usr/share/doc/powerdns/schema.mysql.sql'
          pgsql_schema_file = '/usr/share/doc/powerdns/schema.pgsql.sql'
          sqlite_schema_file = '/usr/share/doc/powerdns/schema.sqlite3.sql'
          recursor_package_name = 'powerdns-recursor'
          recursor_service_name = 'pdns-recursor'
          recursor_dir = '/etc/powerdns'
        end

        context 'powerdns class without parameters' do
          it {
            is_expected.to raise_error(
              %r{'db_password' must be a non-empty string when 'authoritative' == true},
            )
          }
        end

        context 'powerdns class with require_db_password at false' do
          let :params do
            {
              require_db_password: false,
            }
          end

          it { is_expected.to compile.with_all_deps }
          it { is_expected.not_to contain_powerdns__config('gmysql-password') }
          it { is_expected.not_to contain_mysql__db('powerdns') }
        end

        context 'powerdns class with backend_install at false and no db_root_password' do
          let :params do
            {
              backend: 'mysql',
              backend_install: false,
              backend_create_tables: true,
              db_password: 'bar',
            }
          end

          it { is_expected.to compile.with_all_deps }
          it { is_expected.to contain_mysql__db('powerdns') }
        end

        context 'powerdns class with backend_install at true and no db_root_password' do
          let :params do
            {
              db_password: 'bar',
            }
          end

          it {
            is_expected.to raise_error(
              %r{'db_root_password' must be a non-empty string when 'backend_install' == true},
            )
          }
        end

        context 'powerdns class with require_db_password at false and backend postgresql' do
          let :params do
            {
              require_db_password: false,
              backend: 'postgresql',
            }
          end

          it { is_expected.to compile.with_all_deps }
          it { is_expected.not_to contain_powerdns__config('gpgsql-password') }
        end

        context 'powerdns class with require_db_password at false and backend_create_tables at false' do
          let :params do
            {
              require_db_password: false,
              backend_create_tables: false,
            }
          end

          it { is_expected.to compile.with_all_deps }
          it { is_expected.not_to contain_powerdns__config('gmysql-password') }
        end

        context 'powerdns class with parameters' do
          let(:params) do
            {
              db_root_password: 'foobar',
              db_username: 'foo',
              db_password: 'bar',
            }
          end

          # Check the repositories
          it { is_expected.to contain_class('powerdns::repo') }

          case facts[:os]['family']
          when 'RedHat'
            it { is_expected.to contain_yumrepo('powerdns') }
            it { is_expected.to contain_yumrepo('powerdns').with('baseurl' => 'http://repo.powerdns.com/centos/$basearch/$releasever/auth-51') }
            it { is_expected.to contain_yumrepo('powerdns-recursor') }
            it { is_expected.to contain_yumrepo('powerdns-recursor').with('baseurl' => 'http://repo.powerdns.com/centos/$basearch/$releasever/rec-54') }
          end
          case facts[:os]['family']
          when 'Debian'
            it { is_expected.to contain_apt__keyring('powerdns.asc') }
            it { is_expected.to contain_apt__pin('powerdns') }
            it { is_expected.to contain_apt__source('powerdns') }
            it { is_expected.to contain_apt__source('powerdns-recursor') }
            it { is_expected.to contain_package('dirmngr') }
          end

          # Check the authoritative server
          it { is_expected.to contain_class('powerdns::authoritative') }
          it { is_expected.to contain_package(authoritative_package_name).with('ensure' => 'installed') }
          it { is_expected.to contain_service('pdns').with('ensure' => 'running') }
          it { is_expected.to contain_service('pdns').with('enable' => 'true') }
          it { is_expected.to contain_service('pdns').with('name' => authoritative_service_name) }
          it { is_expected.to contain_service('pdns').that_requires("Package[#{authoritative_package_name}]") }

          it do
            is_expected.to contain_file(authoritative_config).with(
              ensure: 'file',
              owner: 'root',
              mode: '0640',
            ).that_comes_before('Service[pdns]')
          end

          it { is_expected.to contain_file(authoritative_config).with(group: 'pdns') } if facts[:os]['family'] == 'RedHat'

          it { is_expected.to contain_powerdns__config('setuid-auth').with('setting' => 'setuid', 'type' => 'authoritative', 'value' => authoritative_service[:user]) }
          it { is_expected.to contain_powerdns__config('setgid-auth').with('setting' => 'setgid', 'type' => 'authoritative', 'value' => authoritative_service[:group]) }

          it 'purges unmanaged files from the pdns.d directory' do
            is_expected.to contain_file("#{File.dirname(authoritative_config)}/pdns.d").with(
              ensure: 'directory',
              recurse: true,
              purge: true,
            ).that_notifies('Service[pdns]')
          end
        end

        context 'powerdns class without service user management' do
          let(:params) do
            {
              db_root_password: 'foobar',
              db_username: 'foo',
              db_password: 'bar',
              manage_config_service_user: false,
            }
          end

          it { is_expected.to compile.with_all_deps }
          it { is_expected.not_to contain_powerdns__config('setuid-auth') }
          it { is_expected.not_to contain_powerdns__config('setgid-auth') }
        end

        context 'powerdns class with recursor and legacy INI configuration' do
          let(:params) do
            {
              db_root_password: 'foobar',
              db_username: 'foo',
              db_password: 'bar',
              recursor: true,
              recursor_version: '5.1',
            }
          end

          it { is_expected.to compile.with_all_deps }
          it { is_expected.to contain_powerdns__config('setuid-recursor').with('setting' => 'setuid', 'type' => 'recursor', 'value' => recursor_service[:user]) }
          it { is_expected.to contain_powerdns__config('setgid-recursor').with('setting' => 'setgid', 'type' => 'recursor', 'value' => recursor_service[:group]) }
        end

        context 'powerdns class with existing setuid settings from Hiera' do
          let(:hiera_config) { File.expand_path('../hiera/hiera.yaml', __dir__) }
          let(:params) do
            {
              db_root_password: 'foobar',
              db_username: 'foo',
              db_password: 'bar',
              recursor: true,
              recursor_version: '5.1',
            }
          end

          it { is_expected.to compile.with_all_deps }
          it { is_expected.not_to contain_powerdns__config('setuid-auth') }
          it { is_expected.to contain_powerdns__config('auth-setuid').with('setting' => 'setuid', 'type' => 'authoritative', 'value' => 'auth-custom') }
          it { is_expected.not_to contain_powerdns__config('setuid-recursor') }
          it { is_expected.to contain_powerdns__config('recursor-setuid').with('setting' => 'setuid', 'type' => 'recursor', 'value' => 'recursor-custom') }
        end

        context 'powerdns class with configuration directory purging disabled' do
          let(:params) do
            {
              db_root_password: 'foobar',
              db_username: 'foo',
              db_password: 'bar',
              recursor: true,
              recursor_version: '5.1',
              authoritative_purge_configdir: false,
              recursor_purge_configdir: false,
            }
          end

          it { is_expected.to compile.with_all_deps }

          it 'does not purge the pdns.d directory' do
            is_expected.to contain_file("#{File.dirname(authoritative_config)}/pdns.d").with(
              recurse: false,
              purge: false,
            )
          end

          it 'does not purge the recursor.d directory' do
            is_expected.to contain_file("#{recursor_dir}/recursor.d").with(
              recurse: false,
              purge: false,
            )
          end
        end

        context 'powerdns class with epel' do
          let(:params) do
            {
              db_root_password: 'foobar',
              db_username: 'foo',
              db_password: 'bar',
            }
          end

          it { is_expected.to compile.with_all_deps }

          case facts[:os]['family']
          when 'RedHat'
            it { is_expected.to contain_class('epel') }
          end
        end

        context 'powerdns class with custom_epel=true' do
          let(:params) do
            {
              db_root_password: 'foobar',
              db_username: 'foo',
              db_password: 'bar',
              custom_epel: true,
            }
          end

          it { is_expected.to compile.with_all_deps }

          case facts[:os]['family']
          when 'RedHat'
            it { is_expected.not_to contain_class('epel') }
          end
        end

        context 'powerdns class with different version' do
          let(:params) do
            {
              db_root_password: 'foobar',
              db_username: 'foo',
              db_password: 'bar',
              recursor_version: '5.3',
              authoritative_version: '5.1',
            }
          end

          it { is_expected.to compile.with_all_deps }

          case facts[:os]['family']
          when 'RedHat'
            it { is_expected.to contain_yumrepo('powerdns').with('baseurl' => 'http://repo.powerdns.com/centos/$basearch/$releasever/auth-51') }
            it { is_expected.to contain_yumrepo('powerdns-recursor').with('baseurl' => 'http://repo.powerdns.com/centos/$basearch/$releasever/rec-53') }
          when 'Debian'
            it { is_expected.to contain_apt__source('powerdns').with_release(%r{auth-51}) }
            it { is_expected.to contain_apt__source('powerdns-recursor').with_release(%r{rec-53}) }
          end
        end

        context 'powerdns class with mysql backend' do
          let(:params) do
            {
              db_host: '127.0.0.1',
              db_root_password: 'foobar',
              db_username: 'foo',
              db_password: 'bar',
              db_port: 3307,
              backend: 'mysql',
            }
          end

          it { is_expected.to contain_class('powerdns::backends::mysql') }

          it { is_expected.to contain_package('pdns-backend-mysql').with('ensure' => 'installed') } if facts[:os]['name'] != 'Archlinux'
          it { is_expected.to contain_mysql__db('powerdns').with('user' => 'foo', 'password' => 'bar', 'host' => '127.0.0.1') }
          it { is_expected.to contain_mysql__db('powerdns').with_sql([mysql_schema_file]) }

          # This sets our configuration
          it { is_expected.to contain_powerdns__config('gmysql-host').with('value' => '127.0.0.1') }
          it { is_expected.to contain_powerdns__config('gmysql-dbname').with('value' => 'powerdns') }
          it { is_expected.to contain_powerdns__config('gmysql-password').with('value' => 'bar') }
          it { is_expected.to contain_powerdns__config('gmysql-user').with('value' => 'foo') }
          it { is_expected.to contain_powerdns__config('gmysql-port').with('value' => 3307) }
          it { is_expected.to contain_powerdns__config('launch').with('value' => 'gmysql') }

          it { is_expected.to contain_file_line(format('powerdns-config-gmysql-host-%{config}', config: authoritative_config)) }
          it { is_expected.to contain_file_line(format('powerdns-config-gmysql-dbname-%{config}', config: authoritative_config)) }
          it { is_expected.to contain_file_line(format('powerdns-config-gmysql-password-%{config}', config: authoritative_config)) }
          it { is_expected.to contain_file_line(format('powerdns-config-gmysql-user-%{config}', config: authoritative_config)) }
          it { is_expected.to contain_file_line(format('powerdns-config-gmysql-port-%{config}', config: authoritative_config)) }
          it { is_expected.to contain_file_line(format('powerdns-config-launch-%{config}', config: authoritative_config)) }
        end

        context 'powerdns class with postgresql backend' do
          let(:params) do
            {
              db_root_password: 'foobar',
              db_username: 'foo',
              db_password: 'bar',
              backend: 'postgresql',
            }
          end

          it { is_expected.to contain_class('powerdns::backends::postgresql') }

          it { is_expected.to contain_package('pdns-backend-bind').with('ensure' => 'purged') } if facts[:os]['name'] == 'Debian'

          it { is_expected.to contain_package(pgsql_backend_package_name).with('ensure' => 'installed') } if facts[:os]['name'] != 'Archlinux'
          it { is_expected.to contain_postgresql__server__db('powerdns').with('user' => 'foo') }
          it { is_expected.to contain_postgresql_psql('Load SQL schema').with('command' => "\\i #{pgsql_schema_file}") }

          it { is_expected.to contain_powerdns__config('launch').with('value' => 'gpgsql') }
          it { is_expected.to contain_powerdns__config('gpgsql-host').with('value' => 'localhost') }
          it { is_expected.to contain_powerdns__config('gpgsql-dbname').with('value' => 'powerdns') }
          it { is_expected.to contain_powerdns__config('gpgsql-password').with('value' => 'bar') }
          it { is_expected.to contain_powerdns__config('gpgsql-user').with('value' => 'foo') }

          it { is_expected.to contain_file_line("powerdns-config-gpgsql-host-#{authoritative_config}") }
          it { is_expected.to contain_file_line("powerdns-config-gpgsql-dbname-#{authoritative_config}") }
          it { is_expected.to contain_file_line("powerdns-config-gpgsql-password-#{authoritative_config}") }
          it { is_expected.to contain_file_line("powerdns-config-gpgsql-user-#{authoritative_config}") }
        end

        context 'powerdns class with sqlite backend' do
          let(:params) do
            {
              db_file: '/var/lib/powerdns/db.sqlite3',
              backend: 'sqlite',
            }
          end

          it { is_expected.to contain_class('powerdns::backends::sqlite') }

          if facts[:os]['name'] != 'Archlinux'
            it { is_expected.to contain_package(sqlite_backend_package_name).with('ensure' => 'installed') }
            it { is_expected.to contain_package(sqlite_binary_package_name).with('ensure' => 'installed') }
          end
          it do
            is_expected.to contain_file('/var/lib/powerdns/db.sqlite3').with(
              'ensure' => 'file',
              'owner' => 'root',
              'group' => 'pdns',
              'mode' => '0664',
            )
          end

          it do
            is_expected.to contain_file('/var/lib/powerdns').with(
              'ensure' => 'directory',
              'owner' => 'root',
              'group' => 'pdns',
              'mode' => '0664',
            )
          end

          it do
            is_expected.to contain_exec('powerdns-sqlite3-create-tables').with(
              'command' => "/usr/bin/env sqlite3 /var/lib/powerdns/db.sqlite3 < #{sqlite_schema_file}",
            )
          end

          it { is_expected.to contain_powerdns__config('launch').with('value' => 'gsqlite3') }
          it { is_expected.to contain_powerdns__config('gsqlite3-database').with('value' => '/var/lib/powerdns/db.sqlite3') }

          it { is_expected.to contain_file_line(format('powerdns-config-gsqlite3-database-%{config}', config: authoritative_config)) }
        end

        context 'powerdns class with sqlite backend and a custom authoritative package version' do
          let(:params) do
            {
              db_file: '/var/lib/powerdns/db.sqlite3',
              backend: 'sqlite',
              authoritative_package_ensure: '5.0.6',
            }
          end

          it { is_expected.to compile.with_all_deps }
          it { is_expected.to contain_package(authoritative_package_name).with('ensure' => '5.0.6') }

          if facts[:os]['name'] != 'Archlinux'
            it { is_expected.to contain_package(sqlite_backend_package_name).with('ensure' => 'installed') }
            it { is_expected.to contain_package(sqlite_binary_package_name).with('ensure' => 'installed') }
          end
        end

        %w[present latest absent].each do |package_ensure|
          context "powerdns class with authoritative_package_ensure set to #{package_ensure}" do
            let(:params) do
              {
                db_root_password: 'foobar',
                db_username: 'foo',
                db_password: 'bar',
                backend: 'mysql',
                authoritative_package_ensure: package_ensure,
              }
            end

            it { is_expected.to contain_package(authoritative_package_name).with('ensure' => package_ensure) }

            it { is_expected.to contain_package('pdns-backend-mysql').with('ensure' => package_ensure) } if facts[:os]['name'] != 'Archlinux'
          end
        end

        context 'powerdns class with bind backend' do
          let(:params) do
            {
              backend: 'bind',
            }
          end

          it { is_expected.to contain_class('powerdns::backends::bind') }

          case facts[:os]['family']
          when 'RedHat'
            it { is_expected.to contain_file('/etc/pdns/named.conf').with('ensure' => 'file') }
            it { is_expected.to contain_file('/etc/pdns/named').with('ensure' => 'directory') }
            it { is_expected.to contain_powerdns__config('bind-config').with('value' => '/etc/pdns/named.conf') }
          when 'Debian'
            it { is_expected.to contain_file('/etc/powerdns/named.conf').with('ensure' => 'file') }
            it { is_expected.to contain_file('/etc/powerdns/named').with('ensure' => 'directory') }
            it { is_expected.to contain_powerdns__config('bind-config').with('value' => '/etc/powerdns/named.conf') }
          end

          it { is_expected.to contain_powerdns__config('launch').with('value' => 'bind') }

          it { is_expected.to contain_file_line(format('powerdns-config-bind-config-%{config}', config: authoritative_config)) }
          it { is_expected.to contain_file_line(format('powerdns-config-launch-%{config}', config: authoritative_config)) }
          it { is_expected.to contain_file_line(format('powerdns-bind-baseconfig')) }
        end

        context 'powerdns class with ldap backend' do
          context 'with backend_install and backend_create_tables set to false' do
            let(:params) do
              {
                ldap_basedn: 'ou=foo',
                ldap_binddn: 'foo',
                ldap_secret: 'bar',
                backend: 'ldap',
                backend_install: false,
                backend_create_tables: false,
              }
            end

            it { is_expected.to compile.with_all_deps }
            it { is_expected.to contain_class('powerdns::backends::ldap') }

            it { is_expected.to contain_package('pdns-backend-ldap').with('ensure' => 'installed') } if facts[:os]['name'] != 'Archlinux'
            it { is_expected.to contain_package('pdns-backend-bind').with('ensure' => 'purged') } if facts[:os]['family'] == 'Debian'
            it { is_expected.to contain_powerdns__config('launch').with('value' => 'ldap') }
            it { is_expected.to contain_powerdns__config('ldap-host').with('value' => 'ldap://localhost/') }
            it { is_expected.to contain_powerdns__config('ldap-basedn').with('value' => 'ou=foo') }
            it { is_expected.to contain_powerdns__config('ldap-secret').with('value' => 'bar') }
            it { is_expected.to contain_powerdns__config('ldap-binddn').with('value' => 'foo') }
            it { is_expected.to contain_powerdns__config('ldap-method').with('value' => 'strict') }

            it { is_expected.to contain_file_line(format('powerdns-config-ldap-host-%{config}', config: authoritative_config)) }
            it { is_expected.to contain_file_line(format('powerdns-config-ldap-basedn-%{config}', config: authoritative_config)) }
            it { is_expected.to contain_file_line(format('powerdns-config-ldap-secret-%{config}', config: authoritative_config)) }
            it { is_expected.to contain_file_line(format('powerdns-config-ldap-binddn-%{config}', config: authoritative_config)) }
            it { is_expected.to contain_file_line(format('powerdns-config-ldap-method-%{config}', config: authoritative_config)) }
          end

          context 'with Sensitive password' do
            let(:params) do
              {
                ldap_basedn: 'ou=foo',
                ldap_binddn: 'foo',
                ldap_secret: sensitive('secret_bar'),
                backend: 'ldap',
                backend_install: false,
                backend_create_tables: false,
              }
            end

            it { is_expected.to contain_powerdns__config('ldap-secret').with('value' => sensitive('secret_bar')) }
          end

          context 'with backend_install set to true' do
            let(:params) do
              {
                ldap_basedn: 'ou=foo',
                ldap_binddn: 'foo',
                ldap_secret: 'bar',
                backend: 'ldap',
                backend_install: true,
                backend_create_tables: false,
              }
            end

            it 'fails with backend_install' do
              is_expected.to raise_error(%r{backend_install is not supported with ldap})
            end
          end

          context 'with backend_create_tables set to true' do
            let(:params) do
              {
                ldap_basedn: 'ou=foo',
                ldap_binddn: 'foo',
                ldap_secret: 'bar',
                backend: 'ldap',
                backend_install: false,
                backend_create_tables: true,
              }
            end

            it 'fails' do
              is_expected.to raise_error(%r{backend_create_tables is not supported with ldap})
            end
          end
        end

        context 'powerdns class with lmdb backend' do
          let(:params) do
            {
              backend: 'lmdb',
              lmdb_filename: '/var/lib/powerdns/pdns.lmdb',
              lmdb_schema_version: 2,
              lmdb_shards: 2,
              lmdb_sync_mode: 'nosync',
              backend_install: false,
              backend_create_tables: false,
            }
          end

          it { is_expected.to contain_class('powerdns::backends::lmdb') }

          # Test package management
          case facts[:os]['family']
          when 'Debian'
            it { is_expected.to contain_package('pdns-backend-bind').with('ensure' => 'purged') }
            it { is_expected.to contain_package('pdns-backend-lmdb').with('ensure' => 'installed') }
          end

          # Test LMDB configuration
          it { is_expected.to contain_powerdns__config('launch').with('value' => 'lmdb') }
          it { is_expected.to contain_powerdns__config('lmdb-filename').with('value' => '/var/lib/powerdns/pdns.lmdb') }
          it { is_expected.to contain_powerdns__config('lmdb-schema-version').with('value' => 2) }
          it { is_expected.to contain_powerdns__config('lmdb-shards').with('value' => 2) }
          it { is_expected.to contain_powerdns__config('lmdb-sync-mode').with('value' => 'nosync') }

          # Test that backend_install fails
          context 'with backend_install set to true' do
            let(:params) do
              {
                backend: 'lmdb',
                backend_install: true,
              }
            end

            it 'fails with backend_install' do
              is_expected.to raise_error(%r{backend_install is not supported with lmdb})
            end
          end

          # Test that backend_create_tables fails
          context 'with backend_create_tables set to true' do
            let(:params) do
              {
                backend: 'lmdb',
                backend_install: false,
                backend_create_tables: true,
              }
            end

            it 'fails with backend_create_tables' do
              is_expected.to raise_error(%r{backend_create_tables is not supported with lmdb})
            end
          end
        end

        context 'powerdns class with remote backend' do
          let(:params) do
            {
              backend: 'remote',
              backend_install: false,
              backend_create_tables: false,
            }
          end

          it { is_expected.to contain_class('powerdns::backends::remote') }
          it { is_expected.to contain_powerdns__config('launch').with('value' => 'remote') }

          it { is_expected.to contain_package('pdns-backend-bind').with('ensure' => 'purged') } if facts[:os]['family'] == 'Debian'
          it { is_expected.to contain_package('pdns-backend-remote').with('ensure' => 'installed') } if %w[Debian RedHat].include?(facts[:os]['family'])

          context 'with backend_install set to true' do
            let(:params) do
              {
                backend: 'remote',
                backend_install: true,
              }
            end

            it 'fails with backend_install' do
              is_expected.to raise_error(%r{backend_install is not supported with remote})
            end
          end

          context 'with backend_create_tables set to true' do
            let(:params) do
              {
                backend: 'remote',
                backend_install: false,
                backend_create_tables: true,
              }
            end

            it 'fails with backend_create_tables' do
              is_expected.to raise_error(%r{backend_create_tables is not supported with remote})
            end
          end
        end

        context 'powerdns class with pipe backend' do
          let(:params) do
            {
              backend: 'pipe',
              backend_install: false,
              backend_create_tables: false,
            }
          end

          it { is_expected.to contain_class('powerdns::backends::pipe') }
          it { is_expected.to contain_powerdns__config('launch').with('value' => 'pipe') }

          it { is_expected.to contain_package('pdns-backend-bind').with('ensure' => 'purged') } if facts[:os]['family'] == 'Debian'
          it { is_expected.to contain_package('pdns-backend-pipe').with('ensure' => 'installed') } if %w[Debian RedHat].include?(facts[:os]['family'])

          context 'with backend_install set to true' do
            let(:params) do
              {
                backend: 'pipe',
                backend_install: true,
              }
            end

            it 'fails with backend_install' do
              is_expected.to raise_error(%r{backend_install is not supported with pipe})
            end
          end

          context 'with backend_create_tables set to true' do
            let(:params) do
              {
                backend: 'pipe',
                backend_install: false,
                backend_create_tables: true,
              }
            end

            it 'fails with backend_create_tables' do
              is_expected.to raise_error(%r{backend_create_tables is not supported with pipe})
            end
          end
        end

        context 'powerdns class with backend_create_tables set to false' do
          let(:params) do
            {
              db_root_password: 'foobar',
              db_username: 'foo',
              db_password: 'bar',
              backend: 'mysql',
              backend_create_tables: false,
            }
          end

          # Tables aren't created and neither is the database
          it { is_expected.not_to contain_mysql__db('powerdns').with('user' => 'foo', 'password' => 'bar', 'host' => 'localhost') }

          it { is_expected.not_to contain_powerdns__backends__mysql__create_table('comments') }
          it { is_expected.not_to contain_powerdns__backends__mysql__create_table('cryptokeys') }
          it { is_expected.not_to contain_powerdns__backends__mysql__create_table('domainmetadata') }
          it { is_expected.not_to contain_powerdns__backends__mysql__create_table('domains') }
          it { is_expected.not_to contain_powerdns__backends__mysql__create_table('records') }
          it { is_expected.not_to contain_powerdns__backends__mysql__create_table('supermasters') }
          it { is_expected.not_to contain_powerdns__backends__mysql__create_table('tsigkeys') }
        end

        context 'powerdns with mysql backend and Sensitive password' do
          let(:params) do
            {
              db_root_password: 'foobar',
              db_username: 'foo',
              db_password: sensitive('TopSecret'),
              backend: 'mysql',
              backend_create_tables: true,
            }
          end

          it { is_expected.to contain_mysql__db('powerdns').with('user' => 'foo', 'password' => sensitive('TopSecret'), 'host' => 'localhost') }
        end

        context 'powerdns with postgresql backend and Sensitive password' do
          let(:params) do
            {
              db_root_password: 'foobar',
              db_username: 'foo',
              db_password: sensitive('TopSecret'),
              backend: 'postgresql',
              backend_create_tables: true,
            }
          end

          it { is_expected.to contain_powerdns__config('gpgsql-password').with(value: sensitive('TopSecret')) }
          it { is_expected.to contain_postgresql__server__db('powerdns').with('user' => 'foo') }
        end

        # Test the recursor
        context 'powerdns class with the recursor enabled and the authoritative server disabled' do
          let(:params) do
            {
              db_root_password: 'foobar',
              db_username: 'foo',
              db_password: 'bar',
              recursor: true,
              authoritative: false,
            }
          end

          it { is_expected.to compile.with_all_deps }

          # Check the authoritative server
          it { is_expected.to contain_class('powerdns::recursor') }
          it { is_expected.to contain_package(recursor_package_name).with('ensure' => 'installed') }
          it { is_expected.to contain_service('pdns-recursor').with('ensure' => 'running') }
          it { is_expected.to contain_service('pdns-recursor').with('enable' => 'true') }
          it { is_expected.to contain_service('pdns-recursor').with('name' => recursor_service_name) }
          it { is_expected.to contain_service('pdns-recursor').that_requires(format('Package[%{package}]', package: recursor_package_name)) }

          if facts[:os]['name'] == 'Debian' && facts[:os]['release']['major'] == '13'
            it { is_expected.to contain_apt__source('powerdns-recursor').with_release(%r{trixie-rec-54}) }
            it { is_expected.to contain_file("#{recursor_dir}/recursor.conf").with_content(%r{^recursor:}) }
            it { is_expected.to contain_file("#{recursor_dir}/recursor.d").with_ensure('directory') }
          end

          if facts[:os]['name'] == 'Ubuntu' && facts[:os]['release']['major'] == '26.04'
            it { is_expected.to contain_apt__source('powerdns').with_release(%r{resolute-auth-51}) }
            it { is_expected.to contain_apt__source('powerdns-recursor').with_release(%r{resolute-rec-54}) }
          end
        end

        # Test errors
        context 'powerdns class with an empty database username' do
          let(:params) do
            {
              db_root_password: 'foobar',
              db_username: '',
              db_password: 'bar',
            }
          end

          it { is_expected.to raise_error(%r{parameter 'db_username' expects a(.*)String}) }
        end

        context 'powerdns class without database password' do
          let(:params) do
            {
              db_root_password: 'foobar',
              db_username: 'foo',
            }
          end

          it {
            is_expected.to raise_error(
              %r{'db_password' must be a non-empty string when 'authoritative' == true},
            )
          }
        end

        context 'powerdns class with an unsupported backend' do
          let(:params) do
            {
              db_root_password: 'foobar',
              db_username: 'foo',
              db_password: 'bar',
              backend: 'awesomedb',
            }
          end

          it { is_expected.not_to compile }
        end

        context 'powerdns version 5.1' do
          let(:params) do
            {
              db_root_password: 'foobar',
              db_username: 'foo',
              db_password: 'bar',
              authoritative_version: '5.1',
              recursor_version: '5.1',
            }
          end

          case facts[:os]['family']
          when 'RedHat'
            it {
              is_expected.to contain_yumrepo('powerdns')
                .with('baseurl' => 'http://repo.powerdns.com/centos/$basearch/$releasever/auth-51')
            }

            it {
              is_expected.to contain_yumrepo('powerdns-recursor')
                .with('baseurl' => 'http://repo.powerdns.com/centos/$basearch/$releasever/rec-51')
            }
          when 'Debian'
            it { is_expected.to contain_apt__source('powerdns').with_release(%r{auth-51}) }
            it { is_expected.to contain_apt__source('powerdns-recursor').with_release(%r{rec-51}) }
          end

          it { is_expected.to contain_package(authoritative_package_name).with('ensure' => 'installed') }
        end

        # if a yaml OS, test the yaml style forward zones
        context 'powerdns class with the recursor with yaml forward zones' do
          let(:params) do
            {
              recursor: true,
              authoritative: false,
              recursor_version: '5.4',
              forward_zones: [
                {
                  'zone'       => 'example.com',
                  'forwarders' => ['192.0.2.1:5300'],
                },
                {
                  'zone'       => 'example.net',
                  'forwarders' => ['198.51.100.1', '198.51.100.2', '198.51.100.3', '198.51.100.4'],
                  'recurse'    => true,
                },
                {
                  'zone'       => 'example.org',
                  'forwarders' => ['203.0.113.5', '203.0.113.6'],
                },
                {
                  'zone'       => '2.0.192.in-addr.arpa',        # reverse for 192.0.2.0/24
                  'forwarders' => ['192.0.2.53', '192.0.2.54'],
                  'recurse'    => true,
                },
                {
                  'zone'       => '100.51.198.in-addr.arpa',     # reverse for 198.51.100.0/24
                  'forwarders' => ['198.51.100.53', '198.51.100.54'],
                  'recurse'    => true,
                },
              ],
            }
          end

          it { is_expected.to compile.with_all_deps }

          # Check forward zones
          it { is_expected.to contain_class('powerdns::recursor') }

          it 'renders forward zones yaml correctly' do
            is_expected.to contain_file("#{recursor_dir}/recursor.conf").with('ensure' => 'file')
                                                                        .with_content(<<~EOS,
                                                                          ---
                                                                          recursor:
                                                                            include_dir: "#{recursor_dir}/recursor.d"
                                                                            forward_zones_file: "#{recursor_dir}/forward_zones.yml"
                                                                            setuid: #{recursor_service[:user]}
                                                                            setgid: #{recursor_service[:group]}
                                                                        EOS
                                                                                     )
          end

          it 'includes forward_zones config in yaml format' do
            is_expected.to contain_file("#{recursor_dir}/forward_zones.yml").with('ensure' => 'file')
                                                                            .with_content(<<~EOS,
                                                                              ---
                                                                              - zone: example.com
                                                                                forwarders:
                                                                                - 192.0.2.1:5300
                                                                              - zone: example.net
                                                                                forwarders:
                                                                                - 198.51.100.1
                                                                                - 198.51.100.2
                                                                                - 198.51.100.3
                                                                                - 198.51.100.4
                                                                                recurse: true
                                                                              - zone: example.org
                                                                                forwarders:
                                                                                - 203.0.113.5
                                                                                - 203.0.113.6
                                                                              - zone: 2.0.192.in-addr.arpa
                                                                                forwarders:
                                                                                - 192.0.2.53
                                                                                - 192.0.2.54
                                                                                recurse: true
                                                                              - zone: 100.51.198.in-addr.arpa
                                                                                forwarders:
                                                                                - 198.51.100.53
                                                                                - 198.51.100.54
                                                                                recurse: true
                                                                            EOS
                                                                                         )
          end
        end

        # test the old style forward zones (legacy config format)
        context 'powerdns class with the recursor with forward zones' do
          let(:params) do
            {
              recursor: true,
              authoritative: false,
              recursor_version: '5.1',
              recursor_use_yaml: false,
              forward_zones: {
                'example.com': '1.1.1.1',
                '+.': '8.8.8.8',
              },
            }
          end

          it { is_expected.to compile.with_all_deps }

          # Check forward zones
          it { is_expected.to contain_class('powerdns::recursor') }
          it { is_expected.to contain_file("#{recursor_dir}/forward_zones.conf").with_ensure('file') }

          it {
            is_expected.to contain_powerdns__config('forward-zones-file')
              .with(value: "#{recursor_dir}/forward_zones.conf")
          }

          it { is_expected.to contain_powerdns__config('include-dir').with('value' => "#{recursor_dir}/recursor.d") }
          it { is_expected.to contain_file("#{recursor_dir}/recursor.d").with('ensure' => 'directory', 'purge' => true, 'recurse' => true) }

          it {
            is_expected.to contain_file("#{recursor_dir}/forward_zones.conf")
              .with_content(%r{^example.com=1.1.1.1})
          }
        end

        context 'powerdns class with recursor 5.1 (legacy config format)' do
          let(:params) do
            {
              recursor: true,
              authoritative: false,
              recursor_version: '5.1',
            }
          end

          it { is_expected.to compile.with_all_deps }

          it {
            is_expected.to contain_file("#{recursor_dir}/recursor.d").with(
              'ensure' => 'directory',
              'purge' => true,
              'recurse' => true,
            )
          }

          it { is_expected.to contain_powerdns__config('include-dir').with('value' => "#{recursor_dir}/recursor.d") }
        end

        context 'powerdns class with recursor 5.4 and the legacy config format forced' do
          let(:params) do
            {
              recursor: true,
              authoritative: false,
              recursor_version: '5.4',
              recursor_use_yaml: false,
            }
          end

          it { is_expected.to compile.with_all_deps }

          it {
            is_expected.to contain_file("#{recursor_dir}/recursor.d").with(
              'ensure' => 'directory',
              'purge' => true,
              'recurse' => true,
            )
          }

          it { is_expected.to contain_powerdns__config('include-dir').with('value' => "#{recursor_dir}/recursor.d") }
        end
      end
    end
  end
end
