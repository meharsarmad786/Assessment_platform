# The GEC assessment platform

## Runbook

[The GEC runbook](https://docs.google.com/document/d/1vU3Zo5PB9k-H_0hVBXquc84-5FbTGpT3z-i-ySf15t4/edit#heading=h.jpbdkgaei5vi)

---

## Pivotal Tracker

[The GEC Pivotal Tracker](https://www.pivotaltracker.com/n/projects/2452871)

---

## URLs

| Environment | URL                                  |
| ----------- | ------------------------------------ |
| Local       | localhost:5000                       |
| Staging     | https://staging.app.thegec.education |
| Production  | https://app.thegec.education         |

---

## Deployments

[The GEC is deployed using Heroku](https://dashboard.heroku.com/teams/the-gec/apps)

### Deploying to a phresh environment

1. Create a new Heroku app in the assessment-platform pipeline
2. Add the required addons (see `app.json` for a list)
3. Set up your environment variables as per `app.json`.
4. Deploy the code!
5. Run `rails bootstrap` on the new environment to set it up.
6. Configure the Heroku Scheduler tasks. Copy from another environment; it's
   the session trimmer. Configure this after first deploy so it correctly
   uses hobby dynos (if necessary), otherwise it defaults to expensive
   Standard-1X.

You'll also need to set up a Stripe account, webhook etc.

---

## Requirements

- Rails 6.1.7
- Ruby 3.1.4
- Node.js 16.18.1 
- [Stripe CLI](https://stripe.com/docs/stripe-cli)
- A copy of `config/credentials/development.key`, `config/master.key` and
  `config/credentials/test.key` from a developer.
- Chromedriver.
- Redis (`brew install redis`)

New to the GEC? You may want to watch [the user types lunch & learn][user-types]
(link requires a Pixie Labs Zoom account) which goes through the signup and how the different user types work
under the hood.

Note: For context, the GEC codebase used to support Business organisations as well as Schools. Business was split out into the [Powered By Diversity](https://github.com/poweredbydiversity/pbd-assessment-platform) codebase after this video was recorded.

---

## Getting started

You don't need a `.env` file for this platform; there are defaults configured
within the app, and otherwise everything is in encrypted credentials. But
we do use environment variables on Heroku. You can find out about all the
available environment variables inside `app.json`.

```bash
bundle
yarn
```

If you want your database to be a copy of the database in staging run:

```bash
rake db:create
./sync_development_db.sh
```
*Note: admin access to Heroku application is required to copy the database in staging.*

Otherwise, run:

```bash
rake db:create db:migrate
```

If you want to set up your app to be like a Heroku review app (e.g. with test
data) you can also bootstrap your DB:

```
rake bootstrap
```

To add questions and surveys:

```
rake setup:import_questions
```

To create a user and set up a organisation.

```
rake user:register
```

---

## Creating an admin user

Admins can impersonate representatives and organisation owners allowing them
to snoop on the state of an assessment.

To create an admin, locally or in production, run

```
rake setup:create_admin
```

---

### Stripe

On payment, Stripe sends a webhook with the `checkout.session.completed` to the
app. You need to configure stripe to send this webhook to the correct endpoint.

Login to Stripe with the test account in 1Password.

Go to Developers, then Webhooks.

The Staging webhook should be pointing at `https://staging.app.thegec.education/payments/success_webhook`

TODO: We don't have a production environment at the moment, but it will need to
be configured as well.

Finally, you will need to add the webhook signing secret from the same page to
the Rails credentials for the production/staging environment.

```
EDITOR=vim rails credentials:edit
```

---

## Mixpanel

We have implemented Mixpanel to track various actions made by app users (e.g. to see which and how different
features are being used, and the commonalities or trends there).
To configure Mixpanel tracking in your development environment, you need to add Mixpanel project token to your .env file
(which can be found in the Global Equality Collective development project settings on Mixpanel website https://eu.mixpanel.com/).
If you need access to the project, just ask one of the developers to grant you one.
Once the token is added, you can just use the app as usual and see the data of tracked events and people profiles appearing in real-time
in the Events and User sections (found in navbar).

---

## Running the development server

Login to the Stripe CLI using the test account in 1Password, then run:

```
stripe listen --forward-to localhost:5000/payments/success_webhook
```

This will give you webhook signing secret. This secret should be in the Rails
dev credentials, and if it's not already there you'll need to add it.

Then in a separate terminal run:

```
heroku local
```

---

## Running tests

```
bin/rspec
```

If changes are made in DatoCMS, and you would like to test them:
you need to uncomment `app/models/resource.rb:159` and comment out `app/models/resource.rb:160` the first time you test.
Once tests are passing, undo the changes made in line above.

---

## Committing

This repo includes [overcommit](https://github.com/sds/overcommit), a tool for
configuring git hooks. We use overcommit to run programmatic code checks like
rubocop to save us time in the review & testing process.

You can set up overcommit by running the following commands:

```sh
$ bundle install  # (if you haven't already)
$ bundle exec overcommit --install
$ bundle exec overcommit --sign
```

You can configure overcommit using `.overcommit.yml`. If you or another
developer changes it, you'll need to run `overcommit --sign` again
after validating the changes (it's a security thing).

[user-types]: https://us02web.zoom.us/rec/share/3g8ZPepdkZyoXMIPvh0l3R4_lELSGMd_RO_QmdBTMwlgAq9dypEVEGKvoY9iZW0.txm6NEWdQM60Bef6?startTime=1649073844000
