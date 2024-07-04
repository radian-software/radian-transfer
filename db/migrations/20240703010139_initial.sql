-- migrate:up

CREATE TABLE customers (
  customer_uid UUID PRIMARY KEY DEFAULT gen_random_uuid(),

  -- name that can be used to login, can be set to anything by the
  -- user, or null if they do not want a separate login name
  login_name VARCHAR(64),

  -- verified email address for the account, can be used to login, or
  -- null if the user does not want to have an email on file. any
  -- routable email address is acceptable
  email_address VARCHAR(256),

  -- stores the email address that the user is trying to set on their
  -- account when it has not been verified yet
  unverified_email_address VARCHAR(256),

  -- verified phone number for the account, can be used to login, or
  -- null if the user does not want to have a phone number on file.
  -- any routable sms-enabled phone number is acceptable, it is stored
  -- in the full version with country code and a leading plus sign
  phone_number VARCHAR(16),

  -- stores the phone number that the user is trying to set on their
  -- account when it has not been verified yet
  unverified_phone_number VARCHAR(16),

  -- salted hash output from bcrypt in standard ascii, at most 72
  -- chars, or null if the user does not want password login
  password_salted_hash VARCHAR(128),

  -- base32 encoded totp seed, usually 32 chars, or null if the user
  -- does not have totp enabled
  totp_seed VARCHAR(128),

  -- whether the user can login by receiving an email at the address
  -- on file, even if they don't have a password. also allows email to
  -- be used as second factor for authentication
  allow_passwordless_login_with_email BOOL,

  -- same thing for phone number (not recommended). also allows phone
  -- to be used as second factor for authentication
  allow_passwordless_login_with_phone BOOL,

  -- require two separate login factors (two of password, email,
  -- phone, totp)
  require_two_factors BOOL,

  -- when was the account created
  created_ts TIMESTAMP WITH TIME ZONE DEFAULT now(),

  -- when was the last successful login session for the account
  successful_login_ts TIMESTAMP WITH TIME ZONE,

  -- whether the user can be looked up by email address for the
  -- purpose of sending or requesting payments. this uses the email
  -- address listed on the account
  searchable_by_email_address BOOL,

  -- same thing but for phone number
  searchable_by_phone_number BOOL,

  -- in case the user does not want to be searchable, there is a
  -- user-facing account id that they can share and have the
  -- counterparty use to discover their account and initiate a
  -- transaction
  shareable_account_id VARCHAR(64),

  -- when was the account deleted
  deleted_ts TIMESTAMP WITH TIME ZONE,

  -- used for flask-login
  customer_uid_for_auth UUID DEFAULT gen_random_uuid()

);

CREATE TABLE friends (
  relation_uid UUID PRIMARY KEY DEFAULT gen_random_uuid(),

  friender_uid UUID REFERENCES customers NOT NULL,
  friendee_uid UUID REFERENCES customers NOT NULL,

  created_ts TIMESTAMP WITH TIME ZONE DEFAULT now(),

  -- "email_address" or "phone_number" or "account_id"
  added_method VARCHAR(32)
);

CREATE TABLE blocks (
  block_uid UUID PRIMARY KEY DEFAULT gen_random_uuid(),

  blocker_uid UUID REFERENCES customers NOT NULL,
  blockee_uid UUID REFERENCES customers NOT NULL,

  created_ts TIMESTAMP WITH TIME ZONE DEFAULT now()
);

CREATE TABLE transactions (
  txn_id UUID PRIMARY KEY DEFAULT gen_random_uuid(),

  sender_uid UUID REFERENCES customers NOT NULL,
  recipient_uid UUID REFERENCES customers NOT NULL,

  desired_amount_cents INT NOT NULL,
  fee_amount_cents INT NOT NULL,
  sender_fee_amount_cents INT NOT NULL,
  recipient_fee_amount_cents INT NOT NULL,

  description VARCHAR(256),

  created_ts TIMESTAMP WITH TIME ZONE DEFAULT now(),

  sender_approved_ts TIMESTAMP WITH TIME ZONE,
  recipient_approved_ts TIMESTAMP WITH TIME ZONE,

  sender_declined_ts TIMESTAMP WITH TIME ZONE,
  recipient_declined_ts TIMESTAMP WITH TIME ZONE,

  initiated_ts TIMESTAMP WITH TIME ZONE,
  settled_ts TIMESTAMP WITH TIME ZONE
);

-- migrate:down

DROP TABLE friends;
DROP TABLE blocks;
DROP TABLE transactions;

DROP TABLE customers;
