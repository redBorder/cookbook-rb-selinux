module Selinux
  module Helper
    require 'digest'

    # sha256 of the .pp of each module when it was installed
    SELINUX_STAMP_DIR = '/var/lib/rb-selinux'.freeze

    # True when the module is loaded and was installed from this same .pp. semodule -l lists only
    # the names (no version), and semodule -i rebuilds the whole policy (some 8 s): it is only run
    # when the module is missing or the package brought another .pp
    def selinux_module_current?(name)
      pp = "/etc/selinux/#{name}.pp"
      stamp = "#{SELINUX_STAMP_DIR}/#{name}.pp.sha256"
      return false unless ::File.exist?(pp) && ::File.exist?(stamp)
      return false unless shell_out('semodule -l').stdout.split("\n").map { |l| l.split.first }.include?(name)

      ::File.read(stamp).strip == Digest::SHA256.file(pp).hexdigest
    end

    # Command that installs the module and saves the sha256 of its .pp
    def selinux_module_install(name)
      pp = "/etc/selinux/#{name}.pp"
      "semodule -i #{pp} && mkdir -p #{SELINUX_STAMP_DIR} && " \
        "sha256sum #{pp} | cut -d' ' -f1 > #{SELINUX_STAMP_DIR}/#{name}.pp.sha256"
    end
  end
end
