.PHONY: push pull dev

push:
	shopify theme push --ignore=config/settings_data.json --ignore=templates/*.json --ignore=sections/*.json

pull:
	shopify theme pull --ignore=layout/*.liquid --ignore=sections/*.liquid --ignore=blocks/*.liquid --ignore=snippets/*.liquid --ignore=assets/* --ignore=locales/* --ignore=config/settings_schema.json

dev:
	shopify theme pull --only=config/settings_data.json --store h7g10v-dv.myshopify.com
	shopify theme dev --store h7g10v-dv.myshopify.com
