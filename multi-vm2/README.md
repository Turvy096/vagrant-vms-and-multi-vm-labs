## ABOUT THIS PROJECT

This is a multi-vm set up from a single vagrant file but with seperated provisioners.\
Now in this set up instead of the `machine.vm.provision 'shell', inline: <<-'SHELL'` it points to a path where the specific provsion script is instead of having it inline inside the Vagrantfile. It now uses ` machine.vm.provision 'shell', path: File.expand_path("paht/file", __dir__)`\
The `File.expand_path` converts the relative script path into an absolute path based on the Vagrantfile's directory. Then the `__dir__` means the directory containing the Vagrantfile.\
It prevents failures caused by running `vagrant` from another working directory, makes the path portable across machines and operating systems.\
`args` passes values as positional arguments.\
`config.vm.synced_folder "." "/vagrant" disabled: true` disables accessing the project root directory from inside the vms protecting reading .env contents from inside the vms.\
To prevent repeating the vm box settings in every defined machine, define the provider settings once, and re-use them _i.e.,_
```ruby
    def vm_size(vm, name, memory)
        vm.provider "virtualbox" do |vb|
            vb.name = "lab-#{name}"
            vb.memory = memory
            vb.cpus = 2
        end
    end
```

Use case:
```ruby
    config.vm.define "web" do |web|
          vm_size(web.vm, "web", 1024)
            │       │       │      │
            │       │       │      └──── Memory size (MB)
            │       │       └─────────── VM name
            │       └─────────────────── VM configuration object
            └─────────────────────────── Helper method name
    end
```
