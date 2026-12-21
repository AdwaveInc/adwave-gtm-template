# Adwave Tag for Google Tag Manager

A Google Tag Manager template that loads the [Adwave](https://adwave.com) tag. The tag counts visits, leads and sales from your Adwave ads.

## Install

1. In Adwave, open **Tracking**, then **Install**, and copy your tag token (the part after `/t/` in the tag's address).
2. In Google Tag Manager, open **Templates**, then **New** under Tag Templates. Open the menu, choose **Import** and pick `template.tpl` from this repo. Save it.
3. Add a tag of type **Adwave Tag** with your token and **Page view only**, firing on **All Pages**.
4. For sales or leads, add a second Adwave Tag on your purchase or lead trigger. Set the event type, and fill in value, currency and order ID with your variables.

Full guide: https://waverunner.adwave.com/docs/tracking/google-tag-manager

## Consent

The template reads Google Tag Manager's consent for `ad_storage` and `ad_user_data` and passes it to the tag before the tag loads. While either is denied, the tag shares nothing with ad networks. Adwave still counts the visit itself. The template's own hold isn't saved, and when consent changes, the template tells the tag. A denial your cookie banner sends through Consent Mode (`gtag('consent', 'update', …)`) is saved as the visitor's decline, as it is without the template.

The template can load only `https://waverunner.adwave.com/t/*`.

## Checks

`scripts/check.sh` checks that the template's sections parse, that it may inject only the Adwave tag URL, and that every version in `metadata.yaml` is a commit in this repo. The template's own tests (the `___TESTS___` section) run in Google Tag Manager's template editor, under **Tests**.

## License

Apache 2.0. See `LICENSE`.
