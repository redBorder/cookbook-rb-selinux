# Cookbook:: rb-selinux
# Provider:: config

include Selinux::Helper

action :add do
  begin

    dnf_package 'redborder-selinux' do
      action :upgrade
    end

    manager_module = shell_out('rpm -qa | grep redborder-manager').stdout.chomp.empty? ? '' : 'redborder-manager'
    ips_module = shell_out('rpm -qa | grep redborder-ips').stdout.chomp.empty? ? '' : 'redborder-ips'
    intrusion_module = shell_out('rpm -qa | grep redborder-intrusion').stdout.chomp.empty? ? '' : 'redborder-intrusion'
    proxy_module = shell_out('rpm -qa | grep redborder-proxy').stdout.chomp.empty? ? '' : 'redborder-proxy'

    # manager
    execute "semodule -i /etc/selinux/#{manager_module}.pp" do
      command selinux_module_install(manager_module) unless manager_module.empty?
      only_if { !manager_module.empty? && ::File.exist?("/etc/selinux/#{manager_module}.pp") }
      not_if 'getenforce | grep Disabled'
      not_if { selinux_module_current?(manager_module) }
    end

    %w(nis_enabled domain_can_mmap_files).each do |sebool|
      execute "setsebool -P #{sebool} 1" do
        not_if { manager_module.empty? }
        not_if 'getenforce | grep Disabled'
        not_if "getsebool #{sebool} | grep on$"
      end
    end

    # ips
    execute "semodule -i /etc/selinux/#{ips_module}.pp" do
      command selinux_module_install(ips_module) unless ips_module.empty?
      only_if { !ips_module.empty? && ::File.exist?("/etc/selinux/#{ips_module}.pp") }
      not_if 'getenforce | grep Disabled'
      not_if { selinux_module_current?(ips_module) }
    end

    # intrusion
    execute "semodule -i /etc/selinux/#{intrusion_module}.pp" do
      command selinux_module_install(intrusion_module) unless intrusion_module.empty?
      only_if { !intrusion_module.empty? && ::File.exist?("/etc/selinux/#{intrusion_module}.pp") }
      not_if 'getenforce | grep Disabled'
      not_if { selinux_module_current?(intrusion_module) }
    end

    # snmptrapd (ips & intrusion) sends the traps to http2k (cloud) or kafka (manager)
    dnf_package 'checkpolicy' do
      action :install
      not_if { ips_module.empty? && intrusion_module.empty? }
      not_if 'getenforce | grep Disabled'
    end

    file '/etc/selinux/redborder-snmptrapd.te' do
      content <<~TE
        module redborder-snmptrapd 1.0;

        require {
                type snmpd_t;
                type http_port_t;
                type unreserved_port_t;
                class tcp_socket name_connect;
        }

        #============= snmpd_t ==============
        # http2k (cloud mode)
        allow snmpd_t http_port_t:tcp_socket name_connect;
        # kafka (manager mode)
        allow snmpd_t unreserved_port_t:tcp_socket name_connect;
      TE
      not_if { ips_module.empty? && intrusion_module.empty? }
      notifies :run, 'execute[semodule -i /etc/selinux/redborder-snmptrapd.pp]', :immediately
    end

    execute 'semodule -i /etc/selinux/redborder-snmptrapd.pp' do
      command 'checkmodule -M -m -o redborder-snmptrapd.mod redborder-snmptrapd.te && ' \
              'semodule_package -o redborder-snmptrapd.pp -m redborder-snmptrapd.mod && ' \
              'semodule -i redborder-snmptrapd.pp'
      cwd '/etc/selinux'
      not_if 'getenforce | grep Disabled'
      action :nothing
    end

    # TODO: restrict more the service snort (ips & intrusion)
    %w(snort_t).each do |service|
      execute "semanage permissive -a #{service}" do
        not_if { ips_module.empty? && intrusion_module.empty? }
        not_if 'getenforce | grep Disabled'
        not_if "semanage permissive -l | grep '#{service}'"
      end
    end

    # proxy
    execute "semodule -i /etc/selinux/#{proxy_module}.pp" do
      command selinux_module_install(proxy_module) unless proxy_module.empty?
      only_if { !proxy_module.empty? && ::File.exist?("/etc/selinux/#{proxy_module}.pp") }
      not_if 'getenforce | grep Disabled'
      not_if { selinux_module_current?(proxy_module) }
    end

    execute 'setsebool -P nis_enabled 1' do
      not_if { proxy_module.empty? }
      not_if 'getenforce | grep Disabled'
      not_if 'getsebool nis_enabled | grep on$'
    end

    Chef::Log.info('rb-selinux cookbook has been processed')
  rescue => e
    Chef::Log.error(e.message)
  end
end

action :remove do
  begin
    # Only the leftovers: the module of a package that is no longer installed (with the package
    # installed, the module stays, ready for when SELinux is enabled again)
    manager_module = shell_out('rpm -qa | grep redborder-manager').stdout.chomp.empty? ? 'redborder-manager' : ''
    ips_module = shell_out('rpm -qa | grep redborder-ips').stdout.chomp.empty? ? 'redborder-ips' : ''
    intrusion_module = shell_out('rpm -qa | grep redborder-intrusion').stdout.chomp.empty? ? 'redborder-intrusion' : ''
    proxy_module = shell_out('rpm -qa | grep redborder-proxy').stdout.chomp.empty? ? 'redborder-proxy' : ''

    # manager
    execute "semodule -r #{manager_module}" do
      command selinux_module_remove(manager_module) unless manager_module.empty?
      not_if { manager_module.empty? }
      only_if 'getenforce | grep Disabled'
      only_if { selinux_module_loaded?(manager_module) }
    end

    %w(nis_enabled domain_can_mmap_files).each do |sebool|
      execute "setsebool -P #{sebool} 0" do
        not_if { manager_module.empty? }
        only_if 'getenforce | grep Disabled'
        only_if "getsebool #{sebool} | grep on$"
      end
    end

    # ips
    execute "semodule -r #{ips_module}" do
      command selinux_module_remove(ips_module) unless ips_module.empty?
      not_if { ips_module.empty? }
      only_if 'getenforce | grep Disabled'
      only_if { selinux_module_loaded?(ips_module) }
    end

    # proxy
    execute "semodule -r #{proxy_module}" do
      command selinux_module_remove(proxy_module) unless proxy_module.empty?
      not_if { proxy_module.empty? }
      only_if 'getenforce | grep Disabled'
      only_if { selinux_module_loaded?(proxy_module) }
    end

    # intrusion
    execute "semodule -r #{intrusion_module}" do
      command selinux_module_remove(intrusion_module) unless intrusion_module.empty?
      not_if { intrusion_module.empty? }
      only_if 'getenforce | grep Disabled'
      only_if { selinux_module_loaded?(intrusion_module) }
    end

    Chef::Log.info('rb-selinux cookbook has been processed')
  rescue => e
    Chef::Log.error(e.message)
  end
end

# vsftpd config-backup transfer server (cookbook-vsftpd) -- called
# separately from :add/:remove above, after vsftpd_config has created
# ftp_upload_dir/incoming, since restorecon needs that path to exist.
action :add_ftp do
  dnf_package 'policycoreutils-python-utils' do
    action :install
    not_if 'getenforce | grep Disabled'
  end

  execute 'label ftp passive port range for selinux' do
    command "semanage port -a -t ftp_port_t -p tcp #{new_resource.ftp_pasv_min_port}-#{new_resource.ftp_pasv_max_port}"
    not_if 'getenforce | grep Disabled'
    not_if "semanage port -l | grep -q '#{new_resource.ftp_pasv_min_port}-#{new_resource.ftp_pasv_max_port}'"
  end

  execute 'label ftp upload dir for selinux' do
    command "semanage fcontext -a -t public_content_rw_t '#{new_resource.ftp_upload_dir}/incoming(/.*)?'"
    not_if 'getenforce | grep Disabled'
    not_if "semanage fcontext -l | grep -q '#{new_resource.ftp_upload_dir}/incoming(/.*)?'"
  end

  execute 'apply selinux label to ftp upload dir' do
    command "restorecon -R '#{new_resource.ftp_upload_dir}/incoming'"
    not_if 'getenforce | grep Disabled'
    only_if { ::File.directory?("#{new_resource.ftp_upload_dir}/incoming") }
  end

  execute 'allow local ftp users to write to public_content_rw_t' do
    command 'setsebool -P ftpd_anon_write on'
    not_if 'getenforce | grep Disabled'
    not_if "getsebool ftpd_anon_write | grep -q ' on$'"
  end
end

action :remove_ftp do
  execute 'unlabel ftp passive port range for selinux' do
    command "semanage port -d -t ftp_port_t -p tcp #{new_resource.ftp_pasv_min_port}-#{new_resource.ftp_pasv_max_port}"
    not_if 'getenforce | grep Disabled'
    only_if "semanage port -l | grep -q '#{new_resource.ftp_pasv_min_port}-#{new_resource.ftp_pasv_max_port}'"
  end
end
