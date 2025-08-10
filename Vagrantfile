Vagrant.configure("2") do |config|
  config.vm.define "mg1" do |mg|
    mg.vm.box = "generic/rocky8"
    mg.vm.hostname = "mg1.example.com"

    mg.vm.network "public_network",
      bridge: "VMware Network Adapter VMnet8",
      ip: "192.168.188.150",
      auto_config: true

    mg.vm.provider "vmware_desktop" do |v|
      v.vmx["memsize"] = "4096"
      v.vmx["numvcpus"] = "2"
      v.vmx["disk.size"] = "30000"
    end

    mg.vm.synced_folder "./ansible", "/opt/ansible", create: true

    mg.vm.provision "shell", inline: <<-SHELL
      set -eux
      dnf install -y epel-release
      dnf install -y ansible git vim
    SHELL
  end
end
