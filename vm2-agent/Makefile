.RECIPEPREFIX = >
.PHONY: install test set-secret-id status logs

install:
> sudo -E ./install.sh
test:
> sudo -E ./test.sh
set-secret-id:
> sudo -E ./set-secret-id.sh
status:
> systemctl status vault-agent my-app --no-pager
logs:
> journalctl -u vault-agent -u my-app -f
