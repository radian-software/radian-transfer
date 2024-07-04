SET statement_timeout = 0;
SET lock_timeout = 0;
SET idle_in_transaction_session_timeout = 0;
SET client_encoding = 'UTF8';
SET standard_conforming_strings = on;
SELECT pg_catalog.set_config('search_path', '', false);
SET check_function_bodies = false;
SET xmloption = content;
SET client_min_messages = warning;
SET row_security = off;

SET default_tablespace = '';

SET default_table_access_method = heap;

--
-- Name: blocks; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.blocks (
    block_uid uuid DEFAULT gen_random_uuid() NOT NULL,
    blocker_uid uuid NOT NULL,
    blockee_uid uuid NOT NULL,
    created_ts timestamp with time zone DEFAULT now()
);


--
-- Name: customers; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.customers (
    customer_uid uuid DEFAULT gen_random_uuid() NOT NULL,
    login_name character varying(64),
    email_address character varying(256),
    unverified_email_address character varying(256),
    phone_number character varying(16),
    unverified_phone_number character varying(16),
    password_salted_hash character varying(128),
    totp_seed character varying(128),
    allow_passwordless_login_with_email boolean,
    allow_passwordless_login_with_phone boolean,
    require_two_factors boolean,
    created_ts timestamp with time zone DEFAULT now(),
    successful_login_ts timestamp with time zone,
    searchable_by_email_address boolean,
    searchable_by_phone_number boolean,
    shareable_account_id character varying(64),
    deleted_ts timestamp with time zone,
    customer_uid_for_auth uuid DEFAULT gen_random_uuid()
);


--
-- Name: friends; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.friends (
    relation_uid uuid DEFAULT gen_random_uuid() NOT NULL,
    friender_uid uuid NOT NULL,
    friendee_uid uuid NOT NULL,
    created_ts timestamp with time zone DEFAULT now(),
    added_method character varying(32)
);


--
-- Name: schema_migrations; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.schema_migrations (
    version character varying(128) NOT NULL
);


--
-- Name: transactions; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.transactions (
    txn_id uuid DEFAULT gen_random_uuid() NOT NULL,
    sender_uid uuid NOT NULL,
    recipient_uid uuid NOT NULL,
    desired_amount_cents integer NOT NULL,
    fee_amount_cents integer NOT NULL,
    sender_fee_amount_cents integer NOT NULL,
    recipient_fee_amount_cents integer NOT NULL,
    description character varying(256),
    created_ts timestamp with time zone DEFAULT now(),
    sender_approved_ts timestamp with time zone,
    recipient_approved_ts timestamp with time zone,
    sender_declined_ts timestamp with time zone,
    recipient_declined_ts timestamp with time zone,
    initiated_ts timestamp with time zone,
    settled_ts timestamp with time zone
);


--
-- Name: blocks blocks_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.blocks
    ADD CONSTRAINT blocks_pkey PRIMARY KEY (block_uid);


--
-- Name: customers customers_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.customers
    ADD CONSTRAINT customers_pkey PRIMARY KEY (customer_uid);


--
-- Name: friends friends_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.friends
    ADD CONSTRAINT friends_pkey PRIMARY KEY (relation_uid);


--
-- Name: schema_migrations schema_migrations_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.schema_migrations
    ADD CONSTRAINT schema_migrations_pkey PRIMARY KEY (version);


--
-- Name: transactions transactions_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.transactions
    ADD CONSTRAINT transactions_pkey PRIMARY KEY (txn_id);


--
-- Name: blocks blocks_blockee_uid_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.blocks
    ADD CONSTRAINT blocks_blockee_uid_fkey FOREIGN KEY (blockee_uid) REFERENCES public.customers(customer_uid);


--
-- Name: blocks blocks_blocker_uid_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.blocks
    ADD CONSTRAINT blocks_blocker_uid_fkey FOREIGN KEY (blocker_uid) REFERENCES public.customers(customer_uid);


--
-- Name: friends friends_friendee_uid_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.friends
    ADD CONSTRAINT friends_friendee_uid_fkey FOREIGN KEY (friendee_uid) REFERENCES public.customers(customer_uid);


--
-- Name: friends friends_friender_uid_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.friends
    ADD CONSTRAINT friends_friender_uid_fkey FOREIGN KEY (friender_uid) REFERENCES public.customers(customer_uid);


--
-- Name: transactions transactions_recipient_uid_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.transactions
    ADD CONSTRAINT transactions_recipient_uid_fkey FOREIGN KEY (recipient_uid) REFERENCES public.customers(customer_uid);


--
-- Name: transactions transactions_sender_uid_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.transactions
    ADD CONSTRAINT transactions_sender_uid_fkey FOREIGN KEY (sender_uid) REFERENCES public.customers(customer_uid);


--
-- PostgreSQL database dump complete
--


--
-- Dbmate schema migrations
--

INSERT INTO public.schema_migrations (version) VALUES
    ('20240703010139');
