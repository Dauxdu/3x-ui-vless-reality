INVENTORY := ansible/inventory/hosts.yml
EXTRA ?=

.DEFAULT_GOAL := help

.PHONY: help init lint check inode onode site creds

help:
	@awk 'BEGIN {FS = ":.*##"; printf "Команды make:\n"} \
	/^[a-zA-Z_-]+:.*##/ {printf "  \033[36m%-14s\033[0m %s\n", $$1, $$2}' $(MAKEFILE_LIST)

init:
	ansible-galaxy collection install -r ansible/requirements.yml

lint:
	yamllint .
	ansible-lint --offline

check: lint
	@test -f $(INVENTORY) || { echo "Нет $(INVENTORY): скопируйте примеры из ansible/inventory (README, раздел 4.2)"; exit 1; }
	ansible-playbook --syntax-check ansible/setup.yml
	ansible-playbook --syntax-check ansible/site.yml

inode:
	ansible-playbook --limit inode $(EXTRA) ansible/setup.yml

onode:
	ansible-playbook --limit onode $(EXTRA) ansible/setup.yml

site:
	ansible-playbook $(EXTRA) ansible/site.yml

creds:
	ansible inode,onode --become --module-name ansible.builtin.command --args 'cat /etc/x-ui/install-result.env'
