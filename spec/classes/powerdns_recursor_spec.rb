# frozen_string_literal: true

require 'spec_helper'

describe 'powerdns::recursor' do
  context 'supported operating systems' do
    on_supported_os.each do |os, facts|
      context "on #{os}" do
        let(:pre_condition) do
          <<-EOS
            class { 'powerdns':
              db_root_password => 'foobar',
              db_username => 'foo',
              db_password => 'bar',
            }
          EOS
        end
        let(:facts) do
          facts
        end

        let(:recursor_dir) do
          case facts[:os]['family']
          when 'RedHat'
            '/etc/pdns-recursor'
          else
            '/etc/powerdns'
          end
        end

        let(:recursor_service) do
          if %w[Archlinux RedHat].include?(facts[:os]['family'])
            { user: 'pdns-recursor', group: 'pdns-recursor' }
          else
            { user: 'pdns', group: 'pdns' }
          end
        end

        it { is_expected.to compile.with_all_deps }

        it 'purges unmanaged files from the recursor.d directory' do
          is_expected.to contain_file("#{recursor_dir}/recursor.d").with(
            ensure: 'directory',
            recurse: true,
            purge: true,
          ).that_notifies('Service[pdns-recursor]')
        end

        context 'custom config' do
          let(:params) do
            {
              include: {
                '00-defaults.yml': {
                  logging: {
                    loglevel: 6,
                  },
                },
              },
            }
          end

          it 'checks file resource based on hiera value' do
            is_expected.to contain_file("#{recursor_dir}/recursor.d/00-defaults.yml").with('ensure' => 'file')
          end
        end

        context 'without service user management' do
          let(:pre_condition) do
            <<-EOS
              class { 'powerdns':
                db_root_password => 'foobar',
                db_username => 'foo',
                db_password => 'bar',
                manage_config_service_user => false,
              }
            EOS
          end

          let(:params) do
            {
              config: {
                recursor: {
                  threads: 2,
                },
              },
            }
          end

          it 'does not manage setuid or setgid' do
            is_expected.to contain_file("#{recursor_dir}/recursor.conf").with_content(<<~EOS)
              ---
              recursor:
                include_dir: "#{recursor_dir}/recursor.d"
                threads: 2
            EOS
          end
        end

        context 'with a custom service user' do
          let(:params) do
            {
              config: {
                recursor: {
                  setuid: 'custom',
                  setgid: 'custom',
                },
              },
            }
          end

          it 'keeps the user configuration' do
            is_expected.to contain_file("#{recursor_dir}/recursor.conf").with_content(<<~EOS)
              ---
              recursor:
                include_dir: "#{recursor_dir}/recursor.d"
                setuid: custom
                setgid: custom
            EOS
          end
        end

        context 'with forward zones' do
          let(:params) do
            {
              config: {
                recursor: {
                  threads: 2,
                },
              },
              forward_zones_file: 'forward_zones',
              forward_zones: [
                {
                  'zone'       => '.',
                  'forwarders' => ['1.1.1.1'],
                  'recurse'    => true,
                },
              ],
            }
          end

          it 'includes main config in yaml format' do
            is_expected.to contain_file("#{recursor_dir}/recursor.conf").with('ensure' => 'file')
                                                                        .with_content(<<~EOS,
                                                                          ---
                                                                          recursor:
                                                                            include_dir: "#{recursor_dir}/recursor.d"
                                                                            forward_zones_file: "#{recursor_dir}/forward_zones.yml"
                                                                            setuid: #{recursor_service[:user]}
                                                                            setgid: #{recursor_service[:group]}
                                                                            threads: 2
                                                                        EOS
                                                                                     )
          end

          it 'includes forward_zones config in yaml format' do
            is_expected.to contain_file("#{recursor_dir}/forward_zones.yml").with('ensure' => 'file')
                                                                            .with_content(<<~EOS,
                                                                              ---
                                                                              - zone: "."
                                                                                forwarders:
                                                                                - 1.1.1.1
                                                                                recurse: true
                                                                            EOS
                                                                                         )
          end
        end

        context 'legacy config with include-dir already configured' do
          let(:pre_condition) do
            <<-EOS
              class { 'powerdns':
                db_root_password => 'foobar',
                db_username => 'foo',
                db_password => 'bar',
                recursor_version => '5.1',
              }
            EOS
          end

          let(:params) do
            {
              config: {
                'include-dir' => {
                  'value' => '/custom/recursor.d',
                },
              },
            }
          end

          it 'does not declare include-dir again' do
            is_expected.not_to contain_powerdns__config('include-dir')
          end
        end
      end
    end
  end
end
