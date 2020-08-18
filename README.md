# README

## Requirements

* Rails 6
* Ruby 2.7.1
* [Stripe CLI](https://stripe.com/docs/stripe-cli)


## Getting started

```
bundle
yarn
rake db:create db:migrate
```

If you want to set up your app to be like a Heroku review app (e.g. with test
data) you can also bootstrap your DB:

```
rake bootstrap
```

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

## Running tests

```
bundle exec rspec
```
