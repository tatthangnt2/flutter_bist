# Dates, times, time zones, calendars

*English* · [Tiếng Việt](../../../vi/testcase/catalog/data/datetime.md)

Aspect: Data (D) · Code: DTZ · Related: IIP-04 (date picker), DVL-0402 (start date / end date), UTX-0503 (showing dates and times), CSY (device clock), CLC (formats)
Checks date and time data: valid / invalid dates, special points in time, time zones, a wrong device clock, relative time, scheduling and expiry.

"Priority" column: P0 (blocks the release), P1 (important), P2 (should have), P3 (rare).
"Platform" column: All, Android, iOS, Web, or with a version.
"Method" column: Manual, Real device, Widget, BIST, Tool, Expert.

## Clusters

| Cluster | Situation |
|---|---|
| 01 | Valid and invalid dates |
| 02 | Special points in time |
| 03 | Time zones, device clock |
| 04 | Scheduling, expiry, relative time |

## 01. Valid and invalid dates

| Code | Name | Precondition | Steps | Expected result | Priority | Platform | Method | Notes |
|---|---|---|---|---|---|---|---|---|
| DTZ-0101 | A date that does not exist | A date field where the date is typed by hand | 1. Enter 30/02, 31/04 | Reported as invalid | P2 | All | Manual, BIST | |
| DTZ-0102 | Leap years | A date field where the date is typed by hand | 1. Enter 29/02 in a leap year and in a year that is not a leap year | Leap year: accepted; ordinary year: reported as invalid | P2 | All | Manual | |
| DTZ-0103 | Past / future dates follow the rule | A date of birth, an appointment date | 1. Enter a future date as the date of birth 2. Enter a past date for the appointment | Blocked according to the business rule | P1 | All | Manual | Related: FRU |
| DTZ-0104 | A date is saved and read back correctly | A record with a date | 1. Save it 2. Read it back on another device / on the web | The same date, not shifted by one day | P0 | All | Manual | Related: DTZ-03 |

## 02. Special points in time

| Code | Name | Precondition | Steps | Expected result | Priority | Platform | Method | Notes |
|---|---|---|---|---|---|---|---|---|
| DTZ-0201 | Midnight and the end of the day | Data created at 23:59 and at 00:00 | 1. Create / view it | It belongs to the correct day; statistics by day are correct | P1 | All | Manual | |
| DTZ-0202 | The end of the month and of the year | Data dated 31/12, a monthly repeat on day 31 | 1. Create / view / repeat it | The month and year change correctly; in a month with 30 days, the repeat on day 31 follows the rule | P2 | All | Manual | |
| DTZ-0203 | The first day of the week depends on the region | A week calendar | 1. View the calendar | The first day of the week is as designed / correct for the region | P3 | All | Manual | Related: CLC |
| DTZ-0204 | Lunar calendar (if there is one) | A lunar calendar feature | 1. Convert some solar dates to lunar dates, including a leap month | The results match the standard lunar calendar | P2 | All | Manual | |

## 03. Time zones, device clock

| Code | Name | Precondition | Steps | Expected result | Priority | Platform | Method | Notes |
|---|---|---|---|---|---|---|---|---|
| DTZ-0301 | Times are shown in the device's time zone | Data from the server | 1. View the time on a device in time zone +7 and on one in another time zone | The correct local time of the device is shown | P1 | All | Manual | ISO 8601 |
| DTZ-0302 | Changing the time zone while the app is open | The app is open | 1. Change the device's time zone 2. Come back | The times update correctly | P2 | Android, iOS | Manual | |
| DTZ-0303 | Daylight saving time | A time zone with daylight saving time | 1. View / schedule a time around the day the clocks change | Times are not shifted / repeated | P3 | All | Manual | IANA tz |
| DTZ-0304 | The device clock is wrong | Automatic time is turned off and the clock is wrong by a few hours / days | 1. Create a record, view the list, sign in | The creation time is taken from the server; sorting is correct; sign-in / OTP gives no confusing error | P2 | All | Manual | Related: CSY |
| DTZ-0305 | 12 / 24-hour time format | The device is set to 12-hour / 24-hour time | 1. View the time in the app | It follows the device setting (as designed) | P3 | All | Manual | |

## 04. Scheduling, expiry, relative time

| Code | Name | Precondition | Steps | Expected result | Priority | Platform | Method | Notes |
|---|---|---|---|---|---|---|---|---|
| DTZ-0401 | A scheduled action runs on time | A scheduling feature (posting, reminders) | 1. Schedule something for a few minutes from now | It runs on time (within an acceptable margin) | P1 | All | Manual | |
| DTZ-0402 | Scheduling too soon or too far ahead | A scheduling feature (posting, reminders) | 1. Schedule it too soon 2. Schedule it too far ahead, past the limit | The message gives the correct limit | P2 | All | Manual | Related: DBV |
| DTZ-0403 | Data expires at the right moment | Data with an expiry time (code, session, offer) | 1. Use it before, at and after the expiry time | Before the expiry time: it can be used; at that time and after it: a message says it has expired | P1 | All | Manual | Related: FRU |
| DTZ-0404 | Relative time updates | The screen shows "just now", "5 minutes ago" | 1. Leave the screen open for a few minutes | It updates correctly; past a certain point it changes to a specific date and time (as designed) | P3 | All | Manual | |
| DTZ-0405 | A countdown is correct after going to the background | A countdown is running (resend code, timer) | 1. Send the app to the background or lock the device for 30 seconds 2. Come back | The remaining time agrees with real time; the 30 seconds have been subtracted from it | P1 | Android, iOS | Real device | Repeat, slow, error; related: RLC-0202 |
