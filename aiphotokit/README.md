# HijabAI Mobile App

## Theme configuration

Edit `assets/data.json` to add or change themes, style prompts, and palettes.
Theme names, card titles, and loading messages are English text in the config.
`activeTheme` can be a theme ID to feature it, or `null` to select
seasonal themes by their inclusive `MM-DD` date ranges and priority. Ranges may
cross the end of the year. Seasonal themes without dates remain available under
More themes.
`defaultPalette` controls the neutral Home, Results, and settings appearance;
the chosen theme's palette is applied only during its creation flow.
After changing the config schema, fully rebuild and restart the app so the
installed iOS bundle contains the updated asset.

Style and icon paths refer to bundled Flutter assets. Flutter requires asset
directories to be declared in `pubspec.yaml`; add a directory there when
providing artwork in a new directory. Missing example images currently display a
placeholder.

The first successful generation on an installation is free. Its exported preview
is limited to 512 pixels on its longest side; subsequent generations require a
credit. The entitlement and preview restriction are device-local: reinstalling
the app can reset the flag, and the original remote URL is not protected by this
client-side restriction. Older URL-only results have no recorded style.



# Setup Authentication

- Configure Firebase sdk: https://firebase.google.com/docs/flutter/setup
- Configure flutter auth: https://firebase.google.com/docs/auth/flutter/start
- Sign in with Apple and Google: https://firebase.google.com/docs/auth/flutter/federated-auth


For google:
1. Make sure the enable URL scheme (see info.plist)
2. URL scheme can be found in https://console.cloud.google.com/auth/clients

For Apple:
1. Follow these steps: https://firebase.google.com/docs/auth/ios/apple
2. Enable Apple Sign in capability in Xcode.


 // {
                //     "title": "Austria Supporter",
                //     "image_url": "assets/themes/national-soccer/image27.jpg",
                //     "prompt": "Have person in Austria soccer outfit"
                // },
                // {
                //     "title": "Norway Supporter",
                //     "image_url": "assets/themes/national-soccer/image28.jpg",
                //     "prompt": "Have person in Norway soccer outfit"
                // },
                // {
                //     "title": "Haiti Supporter",
                //     "image_url": "assets/themes/national-soccer/image29.jpg",
                //     "prompt": "Have person in Haiti soccer outfit"
                // },
                // {
                //     "title": "Ecuador Supporter",
                //     "image_url": "assets/themes/national-soccer/image30.jpg",
                //     "prompt": "Have person in Ecuador soccer outfit"
                // },
                // {
                //     "title": "Paraguay Supporter",
                //     "image_url": "assets/themes/national-soccer/image31.jpg",
                //     "prompt": "Have person in Paraguay soccer outfit"
                // },
                // {
                //     "title": "Tunisia Supporter",
                //     "image_url": "assets/themes/national-soccer/image32.jpg",
                //     "prompt": "Have person in Tunisia soccer outfit"
                // },
                // {
                //     "title": "Czech Republic Supporter",
                //     "image_url": "assets/themes/national-soccer/image33.jpg",
                //     "prompt": "Have person in Czech Republic soccer outfit"
                // },
                // {
                //     "title": "Switzerland Supporter",
                //     "image_url": "assets/themes/national-soccer/image34.jpg",
                //     "prompt": "Have person in Switzerland soccer outfit"
                // },
                // {
                //     "title": "Croatia Supporter",
                //     "image_url": "assets/themes/national-soccer/image35.jpg",
                //     "prompt": "Have person in Croatia soccer outfit"
                // },
                // {
                //     "title": "Algeria Supporter",
                //     "image_url": "assets/themes/national-soccer/image36.jpg",
                //     "prompt": "Have person in Algeria soccer outfit"
                // },
                // {
                //     "title": "Panama Supporter",
                //     "image_url": "assets/themes/national-soccer/image37.jpg",
                //     "prompt": "Have person in Panama soccer outfit"
                // },
                // {
                //     "title": "New Zealand Supporter",
                //     "image_url": "assets/themes/national-soccer/image38.jpg",
                //     "prompt": "Have person in New Zealand soccer outfit"
                // },
                // {
                //     "title": "Curaçao Supporter",
                //     "image_url": "assets/themes/national-soccer/image39.jpg",
                //     "prompt": "Have person in Curaçao soccer outfit"
                // },
                // {
                //     "title": "Cape Verde Supporter",
                //     "image_url": "assets/themes/national-soccer/image40.jpg",
                //     "prompt": "Have person in Cape Verde soccer outfit"
                // },
                // {
                //     "title": "Qatar Supporter",
                //     "image_url": "assets/themes/national-soccer/image41.jpg",
                //     "prompt": "Have person in Qatar soccer outfit"
                // },
                // {
                //     "title": "Uruguay Supporter",
                //     "image_url": "assets/themes/national-soccer/image42.jpg",
                //     "prompt": "Have person in Uruguay soccer outfit"
                // }