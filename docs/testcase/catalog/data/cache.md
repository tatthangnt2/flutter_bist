# Cache and temporary data

*English* · [Tiếng Việt](../../../vi/testcase/catalog/data/cache.md)

Aspect: Data (D) · Code: DCH · Related: ULD-0203 (showing saved data first), UIC-0205 (cached images), CAV (new versions), DST (saving), PSZ (size)
Checks temporary data on the device: it is shown quickly and then refreshed, an old version is not shown forever, a newly deployed web version, clearing the cache.

"Priority" column: P0 (blocks the release), P1 (important), P2 (should have), P3 (rare).
"Platform" column: All, Android, iOS, Web, or with a version.
"Method" column: Manual, Real device, Widget, BIST, Tool, Expert.

## Clusters

| Cluster | Situation |
|---|---|
| 01 | Cached data and refreshing |
| 02 | Web: a newly deployed version |
| 03 | Clearing the cache, limits |

## 01. Cached data and refreshing

| Code | Name | Precondition | Steps | Expected result | Priority | Platform | Method | Notes |
|---|---|---|---|---|---|---|---|---|
| DCH-0101 | Cached data is shown first, then updated | The screen was opened before | 1. Reopen it | The old data appears at once, then it is updated with the new data (as designed) | P2 | All | Manual | |
| DCH-0102 | Old data is not shown forever | The data has changed on the server | 1. Open the screen / pull to refresh | The new data is shown; the cache does not hide the new data | P1 | All | Manual | |
| DCH-0103 | The cache is not mixed between accounts | Signed out, then signed in with another account | 1. Open the screens | No cached data of the previous account is shown | P0 | All | Manual | Related: DST-0303, SSD |
| DCH-0104 | The cache while offline | There is cached data; the network is off | 1. Open the screen | The cached data is shown with a message that the app is offline (as designed) | P2 | All | Manual | Related: RNW |
| DCH-0105 | An image changes but its URL stays the same | A user has changed their avatar | 1. Look at it on the different screens | The new image is shown (not stuck on the old one) | P2 | All | Manual | |

## 02. Web: a newly deployed version

| Code | Name | Precondition | Steps | Expected result | Priority | Platform | Method | Notes |
|---|---|---|---|---|---|---|---|---|
| DCH-0201 | The new version loads after it is deployed | The browser has opened the old version before | 1. Deploy the new version 2. Reload the page | The new version runs (the old version is no longer in the cache) | P1 | Web | Manual | |
| DCH-0202 | A page is already open when a new version comes out | A tab has had the old version open for a long time | 1. Deploy the new version 2. Keep using the old tab | A message says there is a new version / the page reloads by itself, with no errors from mixing the two versions (as in CAV) | P2 | Web | Manual | |

## 03. Clearing the cache, limits

| Code | Name | Precondition | Steps | Expected result | Priority | Platform | Method | Notes |
|---|---|---|---|---|---|---|---|---|
| DCH-0301 | Clearing the cache in the app | The settings have "Clear cache" | 1. Clear it 2. Use the app again | The size goes down; the app works correctly and loads the data again | P2 | All | Manual | Related: PSZ |
| DCH-0302 | The cache is cleared from the device settings | The app has data in its cache | 1. Clear the app's cache in the device settings 2. Open the app | No errors, no loss of important data (data that is not cache) | P2 | Android | Manual | |
| DCH-0303 | The cache clears old data when it is full | The cache has a size limit and is nearly full after viewing many images and videos | 1. View more images and videos 2. Look at the size of the cache | Old data is cleared and the size does not go over the limit (as designed) | P3 | All | Manual | Related: DLG-0302 |
| DCH-0304 | The storage page fits the platform | The storage management screen | 1. View it on the web and in the app | Only the options that apply to that platform are shown | P3 | All | Manual | |
