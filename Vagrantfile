Vagrant.configure("2") do |config|
  config.vm.box = "ubuntu/jammy64"

  # manager01
  config.vm.define "manager01" do |m|
    m.vm.hostname = "manager01"
    m.vm.network "private_network", ip: "192.168.56.10"
    m.vm.provider "virtualbox" do |vb|
      vb.memory = "4096"
      vb.cpus = 2
    end
    m.vm.provision "shell", path: "scripts/manager.sh"
    m.vm.network "forwarded_port", guest: 8081, host: 8081
    m.vm.network "forwarded_port", guest: 8087, host: 8087
    m.vm.network "forwarded_port", guest: 9090, host: 9090
    m.vm.network "forwarded_port", guest: 3000, host: 3000
    m.vm.network "forwarded_port", guest: 3100, host: 3100
  end

  # worker01
  config.vm.define "worker01" do |w|
    w.vm.hostname = "worker01"
    w.vm.network "private_network", ip: "192.168.56.11"
    w.vm.provider "virtualbox" do |vb|
      vb.memory = "2560"
      vb.cpus = 1
    end
    w.vm.provision "shell", path: "scripts/worker.sh"
  end

  # worker02
  config.vm.define "worker02" do |w|
    w.vm.hostname = "worker02"
    w.vm.network "private_network", ip: "192.168.56.12"
    w.vm.provider "virtualbox" do |vb|
      vb.memory = "2560"
      vb.cpus = 1
    end
    w.vm.provision "shell", path: "scripts/worker.sh"
  end
end
