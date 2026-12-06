.RECIPEPREFIX = >
.PHONY: up init setup creds change-secret unseal logs down

up:
> docker compose up -d
init:
> ./01-init.sh
setup:
> ./02-setup.sh
creds:
> ./03-creds.sh
change-secret:
> ./04-change-secret.sh
unseal:
> ./unseal.sh
logs:
> docker logs -f vault
down:
> docker compose down
