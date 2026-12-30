cookbook-rb-selinux CHANGELOG
===============

## 1.0.8

  - Miguel Negrón
    - [cef16e0] Merge pull request #51 from redBorder/improvement/#28026_cookbook_sbom_deps
  - manegron
    - [00407cc] Add the cookbook dependencies and the installed packages to the SBOM

## 1.0.7

  - Miguel Negrón
    - [f754794] Merge pull request #50 from redBorder/improvement/#28023_actions_node24
  - manegron
    - [8e1d235] Update the pinned actions to their Node 24 versions

## 1.0.6

  - Miguel Negrón
    - [38650b3] Merge pull request #46 from redBorder/improvement/#27985_pin_ci_tools
  - manegron
    - [ac1ecb1] Pin the CI tools and restrict the workflow token

## 1.0.5

  - Miguel Negrón
    - [7ba2b92] Merge pull request #45 from redBorder/feature/sbom
  - manegron
    - [7ba2b92] Generate the SBOM and the vulnerability report of each release

## 1.0.4

  - Miguel Negrón
    - [8a837c8] Merge pull request #44 from redBorder/bugfix/selinux_module_remove
  - manegron
    - [8a837c8] Merge pull request #44 from redBorder/bugfix/selinux_module_remove
    - [ef369a6] Remove the leftover SELinux modules in rb-selinux :remove

## 1.0.3

  - Miguel Negrón
    - [d6a7039] Merge pull request #43 from redBorder/improvement/faster_chef_guards
  - manegron
    - [d6a7039] Merge pull request #43 from redBorder/improvement/faster_chef_guards
    - [3bc03d3] Install the selinux modules only when they are missing or changed

## 1.0.2

  - José Jiménez
    - [a78dde3] enable ips/intrusion send traps to the manager

## 1.0.1

  - manegron
    - [64102b9] Upload cookbook only if opscode-erchef is active

## 1.0.0

  - Miguel Negrón
    - [6034ba2] Merge pull request #39 from redBorder/feature/#26031_implement_snapshot_configuration_rollback
  - Juan Soto
    - [809065f] Split vsftpd SELinux labeling into :add_ftp/:remove_ftp actions
    - [f428d68] Drop stray backslash escape in getsebool grep pattern
    - [0706429] Add vsftpd SELinux port/fcontext handling, moved from cookbook-vsftpd

## 0.3.0

  - Miguel Negrón
    - [0d6f343] Merge pull request #37 from redBorder/feature/#25576_net_tools_for_proxy
  - manegron
    - [0d6f343] Merge pull request #37 from redBorder/feature/#25576_net_tools_for_proxy
    - [7cffb2e] Undo ping change to use policies
    - [7b99ec4] Enable net_admin_exec_trans para proxy_module
    - [d70552f] Fix lint
    - [2e15369] Allow NIS auth for proxy required by net_tools

## 0.2.3

  - jnavarrorb
    - [5a869d9] Remove executable permissions on non-executable files

## 0.2.2

  - Miguel Alarez
    - [1d09a23] Update config.rb
    - [906ff25] Allow snort_t in intrusion and ips

## 0.2.1

  - nilsver
    - [e607025] remove flush cache

## 0.2.0

  - Miguel Alvarez
    - [bc0f01e] add intrusion module

## 0.1.4

  - David Vanhoucke
    - [0f4a6a3] add proxy selinux

## 0.1.3

  - Miguel Negrón
    - [eafcd38] Add pre and postun to clean the cookbook
    - [049a8cb] Update README.md
    - [7ae949d] Update rpm.yml
  - Miguel Negrón
    - [049a8cb] Update README.md
    - [7ae949d] Update rpm.yml

## 0.1.2

  - Miguel Negrón
    - [9a90a02] Improvement/fix cookbook lint (#24)

This file is used to list changes made in each version of the ntp cookbook.

0.1.0
-----
- [David Vanhoucke dvanhoucke@redborder.com]
  - COMMIT_REF Adapt spec file to move modules to redborder-selinux

0.0.1
-----
- [jjptapia]
  - COMMIT_REF Initial release of cookbook ntp

- - -
Check the [Markdown Syntax Guide](http://daringfireball.net/projects/markdown/syntax) for help with Markdown.

The [Github Flavored Markdown page](http://github.github.com/github-flavored-markdown/) describes the differences between markdown on github and standard markdown.
