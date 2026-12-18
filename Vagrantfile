Vagrant.configure("2") do |config|
  config.vm.box = "ubuntu/jammy64"
  config.vm.hostname = "web-server"

  # SSH: container Docker -> Windows -> VM Ubuntu.
  config.vm.network "forwarded_port",
    guest: 22,
    host: 2222,
    host_ip: "0.0.0.0",
    id: "ssh"

  # Apache: VM porta 80 -> Windows porta 8080.
  config.vm.network "forwarded_port",
    guest: 80,
    host: 8080,
    host_ip: "127.0.0.1"

  config.vm.provider "virtualbox" do |vb|
    vb.name = "test-infra-web"
    vb.memory = 2048
    vb.cpus = 2
  end
end
