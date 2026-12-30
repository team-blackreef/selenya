# Play Console submission data

Answers for the Play Console forms about data, checked against the Flutter app's
code on 2026-12-22. Nothing here submits anything. Google changes its definitions,
so read the help text beside each question before you answer.

## Data Safety form

In this form, "collected" means sent off the device, even when it goes to someone
else's server. Data that stays on the device is not collected.

**Does your app collect or share any of the required user data types?** No. The AI
assistant is left out of this release (`assistantOnProvider`). If it comes back,
health info, notes and in-app messages have to be declared as collected and optional.

**Not collected:**

- Everything that is logged. It stays on the device.
- Email address. The app has no email reminders.
- Backups. The app cannot make one. It can download or delete one made by an
  earlier version, and then sends only an ID derived from the recovery code.
- Partner copies. The app cannot make or update one.
- Diagnostics, identifiers, location, contacts and photos.

**Is all user data encrypted in transit?** Yes. The backup server
is reached over HTTPS only.

**Can users ask for their data to be deleted?** Yes. "Delete all data" in Settings
erases the device and asks the backup server to delete the user's copies. There is
no account.

**Privacy policy URL:** the hosted `PRIVACY_POLICY.md`.

### What changes from the earlier answers

- Remove fitness data imported from Health Connect.
- Remove email address.
- Remove health info shared by partner sharing.
- Remove health info, notes and in-app messages. There is no assistant in this release.

## Health Connect

Do not submit a Health Connect declaration, and remove an earlier one. The app has
no `android.permission.health.*` permission and no Health Connect intent filter.

## Permissions in the release build

| Permission | Why |
|---|---|
| `INTERNET` | Restoring or deleting a backup |
| `USE_BIOMETRIC`, `USE_FINGERPRINT` | Unlocking with a fingerprint or face |
| `POST_NOTIFICATIONS`, `VIBRATE` | Reminders |
| `RECEIVE_BOOT_COMPLETED` | Keeps reminders and the widget after a restart |

`SCHEDULE_EXACT_ALARM`, which the earlier version had, is gone.

## Other forms

- **Target audience:** 13 and over. Setup goes by birth year, so it refuses anyone
  who could still be 12.
- **Ads:** none.
- **Health apps declaration:** period tracking and reproductive health. Not a
  medical device.
