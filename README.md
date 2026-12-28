# Multi-VM Vagrant Lab

This project demonstrates a four-machine Vagrant environment with a database
server, a WordPress site, a blog site, and an Nginx web server. The two
subdirectories show different ways to organize provisioning:

- [`multi-vm1`](./multi-vm1/) keeps provisioning shell commands inline in the
  Vagrantfile.
- [`multi-vm2`](./multi-vm2/) keeps provisioning in separate scripts under
  `scripts/` and reads database passwords from `.env`.

## Machines

| Machine | Private IP | Role |
| --- | --- | --- |
| `db` | `192.168.56.12` | MariaDB databases for WordPress and blog |
| `wordpress` | `192.168.56.11` | WordPress site |
| `web` | `192.168.56.13` | Nginx landing page linking to the sites |
| `blog` | `192.168.56.14` | Blog site |

The database machine is defined first so it is provisioned before the
applications that use it.

## Inline provisioning (`multi-vm1`)

The `multi-vm1` Vagrantfile stores each machine's shell setup in Ruby
heredocs, for example:

```ruby
DB_SCRIPT = <<~'SHELL'
  set -euo pipefail
  # provisioning commands
SHELL
```

`<<~` removes the common leading indentation. Quoting the heredoc delimiter
prevents Ruby from interpolating the content. The scripts use `set -euo
pipefail` as a safety net: exit on command failures, treat unset variables as
errors, and report failures from any command in a pipeline.

## Separated provisioning (`multi-vm2`)

The `multi-vm2` Vagrantfile points each machine to a shell script with a
provisioner such as:

```ruby
machine.vm.provision "shell",
  path: File.expand_path("scripts/example.provision.sh", __dir__),
  args: ["example"]
```

`File.expand_path` resolves the script path relative to the Vagrantfile's
directory, so the path does not depend on the shell's current directory.
`args` supplies positional arguments to the script. The WordPress and blog
machines share `scripts/wordpress-app.provision.sh`; their database settings
are passed separately.

Copy `multi-vm2/.env.example` to `multi-vm2/.env` and set private values for
`WP_DB_PASSWORD` and `BLOG_DB_PASSWORD` before starting the machines. The
`.env` file is ignored by Git; do not commit it or reuse lab passwords on
real systems. Vagrant normally shares the project directory with guests at
`/vagrant`, so consider disabling that default share if guests should not be
able to read `.env`:

```ruby
config.vm.synced_folder ".", "/vagrant", disabled: true
```

## Vagrant and shell notes

- Provisioners declared directly on `config` apply to machines globally;
  machine-specific provisioners are declared inside each `config.vm.define`
  block.
- In shell scripts, a quoted heredoc delimiter such as
  `cat > /path/file <<'DELIMITER'` prevents the shell from expanding variables
  in the heredoc. Use `sudo tee /path/file <<'DELIMITER'` when writing a
  root-owned file.
- `vagrant up` starts all defined machines. Use `vagrant up db` to start one
  machine, and `vagrant ssh db` to connect to it. A machine can be excluded
  from the default startup with `autostart: false`; `primary: true` selects a
  default machine for commands that do not name one.
- Provider settings can be factored into a helper to keep each VM definition
  consistent:

  ```ruby
  def vm_size(vm, name, memory)
    vm.provider "virtualbox" do |vb|
      vb.name = "lab-#{name}"
      vb.memory = memory
      vb.cpus = 1
    end
  end
  ```