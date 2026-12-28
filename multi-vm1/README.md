#### ABOUT THIS PROJECT
This is a sample vagrant multi-vm set up for learning multi-vm setups using vagrant.\
In this sample practice we are setting up four different vms a `wordpress machine`, a `web machine`, a `blog machine` and a `db machine`.\
It starts off by setting the IP adderesses for the various machines as variables, and the wp and blog db passwords *it is more secure if they are set up inside a `.env` file and putting it inside a .gitingnore for security reasons*.\
Next is the provisioning scripts, the `db scripts` go first since we want to set up the dbs before the apps that use them.\
The `set -euo pipefail` is a safety net that ensures that the scritp stops on most errors.\
```shell
    -e u o pipefail
     | | └────make a pipeline fail if any command in it fails, not just its last command. That matters for pipelines like *curl .... | tar ...* a failed download shouldn't be mistaken for a successful extraction.
     | └──────treat using unset variablesas an error. This catches misspelled or forgotten variables.
     └────────exit when a command failes rather than continuing through the rest of the provisioning steps.
```
Inside the file we also used `heredocs` to  embed multiline string for example the:
```ruby
    DB_SCRIPT = <<~'SHELL'  
        set -euo pipefail
        #shell commands
    SHELL
```
The `<<~` removes consistent leading whitespace, so the intended string is easy to read.\
The `SHELL` is a `delimiter` and acts as a comment for human understanding to show this is a shell multiline string. The delimiter can be anything as long as it makes sense and can explain the content inside it.\
To write/overwrite a file use the 
```shell
    cat > /path/file <<'DELIMITER'
        content
    DELIMETER
```
The quotes prevent shell expansion of variables or commands. Use `tee` instead of `cat > file` when: 
-   the file requires elevated permissions.
```shell
    sudo tee /path/file <<'DELIMITER'
        content
    DELIMITER
```
While creating multi-vms from one vagrant file, vagrant follows an outside-in ordering, in that whatever is under config gets executed first before everythig else.
```ruby
    Vagrant.configure("2") do |config|
    config.vm.provision :shell, inline: "echo A"

    config.vm.define :testing do |test|
    test.vm.provision :shell, inline: "echo B"
    end

     config.vm.provision :shell, inline: "echo C"
    end
```
The provisioners in this case will output "A", then "C", then "B". Notice that "B" is last. That is because the ordering is outside-in, in the order of the file.\
The command `vagrant up` autostarts all the defined machines, you can also disable a certain machine from being started on vagrant up using the `autostart: false` *i.e.,*  `config.vm.define "web", autostart: false do |web|`. You can also use `vagrnat up machinename` to bring up a specific machine instead of all defined machines. You can also use `vagrant ssh machinename`\
You can also set a `primary` machine that will be used as the default incase a specific machine in a multi-machine environment is not specified. `config.vm.define "web" primary: true do |web|`