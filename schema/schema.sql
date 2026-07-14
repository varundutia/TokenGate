--
-- PostgreSQL database dump
--

\restrict v8dYeD5gh9R6S7hcN7aGZao2YyWWWxzLF92dK6vA9DOl78cmskPDzq8AQBok47C

-- Dumped from database version 16.14
-- Dumped by pg_dump version 16.14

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
-- Name: cache_entries; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.cache_entries (
    id uuid NOT NULL,
    cache_type character varying(16) NOT NULL,
    prompt_hash character varying(255) NOT NULL,
    normalized_prompt text,
    response_text text,
    response_hash character varying(255),
    provider character varying(16),
    model character varying(255),
    token_cost_saved integer NOT NULL,
    money_cost_saved numeric(12,6) NOT NULL,
    hit_count integer NOT NULL,
    metadata_json jsonb,
    created_at timestamp with time zone NOT NULL,
    last_hit_at timestamp with time zone,
    expires_at timestamp with time zone,
    workspace_id uuid NOT NULL
);


--
-- Name: cache_events; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.cache_events (
    id uuid NOT NULL,
    cache_type character varying(16) NOT NULL,
    hit boolean NOT NULL,
    similarity_score double precision,
    tokens_saved integer,
    cost_saved numeric(12,6),
    created_at timestamp with time zone NOT NULL,
    cache_entry_id uuid,
    request_run_id uuid NOT NULL
);


--
-- Name: conversations; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.conversations (
    id uuid NOT NULL,
    title character varying(255) NOT NULL,
    summary text,
    metadata_json jsonb,
    created_at timestamp with time zone NOT NULL,
    updated_at timestamp with time zone NOT NULL,
    archived_at timestamp with time zone,
    workspace_id uuid NOT NULL
);


--
-- Name: cost_events; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.cost_events (
    id uuid NOT NULL,
    provider character varying(16) NOT NULL,
    model character varying(255) NOT NULL,
    input_tokens integer NOT NULL,
    output_tokens integer NOT NULL,
    cost numeric(12,6) NOT NULL,
    currency character varying(8) NOT NULL,
    created_at timestamp with time zone NOT NULL,
    model_call_id uuid,
    request_run_id uuid NOT NULL
);


--
-- Name: document_chunks; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.document_chunks (
    id uuid NOT NULL,
    chunk_index integer NOT NULL,
    content text,
    content_hash character varying(255) NOT NULL,
    token_count integer,
    embedding_id character varying(255),
    metadata_json jsonb,
    created_at timestamp with time zone NOT NULL,
    document_id uuid NOT NULL
);


--
-- Name: documents; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.documents (
    id uuid NOT NULL,
    source_type character varying(16) NOT NULL,
    source_uri character varying(1024),
    title character varying(255) NOT NULL,
    content_hash character varying(255) NOT NULL,
    token_count integer,
    metadata_json jsonb,
    created_at timestamp with time zone NOT NULL,
    updated_at timestamp with time zone NOT NULL,
    workspace_id uuid NOT NULL
);


--
-- Name: messages; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.messages (
    id uuid NOT NULL,
    role character varying(16) NOT NULL,
    content text NOT NULL,
    token_count integer,
    metadata_json jsonb,
    created_at timestamp with time zone NOT NULL,
    conversation_id uuid NOT NULL
);


--
-- Name: model_calls; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.model_calls (
    id uuid NOT NULL,
    call_type character varying(16) NOT NULL,
    provider character varying(16) NOT NULL,
    model character varying(255) NOT NULL,
    status character varying(16) NOT NULL,
    input_tokens integer,
    output_tokens integer,
    estimated_cost numeric(12,6),
    actual_cost numeric(12,6),
    latency_ms integer,
    prompt_hash character varying(255),
    response_hash character varying(255),
    error_message text,
    metadata_json jsonb,
    started_at timestamp with time zone NOT NULL,
    completed_at timestamp with time zone,
    request_run_id uuid NOT NULL
);


--
-- Name: model_catalog; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.model_catalog (
    id uuid NOT NULL,
    provider character varying(16) NOT NULL,
    model_name character varying(255) NOT NULL,
    is_local boolean NOT NULL,
    context_window integer,
    input_cost_per_1k numeric(12,6),
    output_cost_per_1k numeric(12,6),
    avg_latency_ms integer,
    quality_tier integer,
    enabled boolean NOT NULL,
    metadata_json jsonb,
    created_at timestamp with time zone NOT NULL,
    updated_at timestamp with time zone NOT NULL,
    workspace_id uuid
);


--
-- Name: outbox_events; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.outbox_events (
    id uuid NOT NULL,
    event_type character varying(255) NOT NULL,
    aggregate_type character varying(255) NOT NULL,
    aggregate_id character varying(255) NOT NULL,
    payload_json jsonb NOT NULL,
    status character varying(16) NOT NULL,
    attempt_count integer NOT NULL,
    next_retry_at timestamp with time zone,
    last_error text,
    created_at timestamp with time zone NOT NULL,
    processed_at timestamp with time zone,
    request_run_id uuid
);


--
-- Name: quality_events; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.quality_events (
    id uuid NOT NULL,
    rating_source character varying(16) NOT NULL,
    quality_score double precision,
    success boolean,
    hallucination_flag boolean,
    notes text,
    created_at timestamp with time zone NOT NULL,
    request_run_id uuid NOT NULL
);


--
-- Name: request_runs; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.request_runs (
    id uuid NOT NULL,
    status character varying(16) NOT NULL,
    route_type character varying(16),
    selected_provider character varying(16),
    selected_model character varying(255),
    original_prompt_hash character varying(255),
    original_prompt_text text,
    compressed_prompt_text text,
    response_hash character varying(255),
    input_tokens_estimated integer,
    output_tokens_estimated integer,
    input_tokens_actual integer,
    output_tokens_actual integer,
    tokens_saved integer,
    estimated_cost numeric(12,6),
    actual_cost numeric(12,6),
    cost_saved numeric(12,6),
    latency_ms integer,
    cache_hit boolean NOT NULL,
    tool_used boolean NOT NULL,
    rag_used boolean NOT NULL,
    compression_used boolean NOT NULL,
    fallback_used boolean NOT NULL,
    metadata_json jsonb,
    error_message text,
    started_at timestamp with time zone NOT NULL,
    completed_at timestamp with time zone,
    assistant_message_id uuid,
    conversation_id uuid NOT NULL,
    user_message_id uuid NOT NULL
);


--
-- Name: routing_decisions; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.routing_decisions (
    id uuid NOT NULL,
    router_type character varying(16) NOT NULL,
    task_type character varying(255),
    complexity character varying(16),
    confidence double precision,
    recommended_route character varying(16),
    recommended_provider character varying(16),
    recommended_model character varying(255),
    requires_compression boolean NOT NULL,
    requires_rag boolean NOT NULL,
    requires_tool boolean NOT NULL,
    requires_cloud boolean NOT NULL,
    privacy_risk_level character varying(16),
    reasoning_summary text,
    raw_decision_json jsonb,
    created_at timestamp with time zone NOT NULL,
    request_run_id uuid NOT NULL
);


--
-- Name: tool_calls; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.tool_calls (
    id uuid NOT NULL,
    tool_server character varying(255) NOT NULL,
    tool_name character varying(255) NOT NULL,
    status character varying(16) NOT NULL,
    input_json jsonb,
    output_json jsonb,
    latency_ms integer,
    error_message text,
    created_at timestamp with time zone NOT NULL,
    request_run_id uuid NOT NULL
);


--
-- Name: users; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.users (
    id uuid NOT NULL,
    email character varying(254),
    display_name character varying(255),
    settings_json jsonb,
    created_at timestamp with time zone NOT NULL,
    updated_at timestamp with time zone NOT NULL
);


--
-- Name: workspaces; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.workspaces (
    id uuid NOT NULL,
    name character varying(255) NOT NULL,
    settings_json jsonb,
    created_at timestamp with time zone NOT NULL,
    updated_at timestamp with time zone NOT NULL,
    user_id uuid NOT NULL
);


--
-- Name: cache_entries cache_entries_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.cache_entries
    ADD CONSTRAINT cache_entries_pkey PRIMARY KEY (id);


--
-- Name: cache_entries cache_entries_workspace_cache_type_prompt_hash_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.cache_entries
    ADD CONSTRAINT cache_entries_workspace_cache_type_prompt_hash_key UNIQUE (workspace_id, cache_type, prompt_hash);


--
-- Name: cache_events cache_events_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.cache_events
    ADD CONSTRAINT cache_events_pkey PRIMARY KEY (id);


--
-- Name: conversations conversations_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.conversations
    ADD CONSTRAINT conversations_pkey PRIMARY KEY (id);


--
-- Name: cost_events cost_events_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.cost_events
    ADD CONSTRAINT cost_events_pkey PRIMARY KEY (id);


--
-- Name: document_chunks document_chunks_document_chunk_index_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.document_chunks
    ADD CONSTRAINT document_chunks_document_chunk_index_key UNIQUE (document_id, chunk_index);


--
-- Name: document_chunks document_chunks_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.document_chunks
    ADD CONSTRAINT document_chunks_pkey PRIMARY KEY (id);


--
-- Name: documents documents_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.documents
    ADD CONSTRAINT documents_pkey PRIMARY KEY (id);


--
-- Name: documents documents_workspace_content_hash_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.documents
    ADD CONSTRAINT documents_workspace_content_hash_key UNIQUE (workspace_id, content_hash);


--
-- Name: messages messages_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.messages
    ADD CONSTRAINT messages_pkey PRIMARY KEY (id);


--
-- Name: model_calls model_calls_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.model_calls
    ADD CONSTRAINT model_calls_pkey PRIMARY KEY (id);


--
-- Name: model_catalog model_catalog_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.model_catalog
    ADD CONSTRAINT model_catalog_pkey PRIMARY KEY (id);


--
-- Name: model_catalog model_catalog_workspace_provider_model_name_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.model_catalog
    ADD CONSTRAINT model_catalog_workspace_provider_model_name_key UNIQUE (workspace_id, provider, model_name);


--
-- Name: outbox_events outbox_events_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.outbox_events
    ADD CONSTRAINT outbox_events_pkey PRIMARY KEY (id);


--
-- Name: quality_events quality_events_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.quality_events
    ADD CONSTRAINT quality_events_pkey PRIMARY KEY (id);


--
-- Name: request_runs request_runs_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.request_runs
    ADD CONSTRAINT request_runs_pkey PRIMARY KEY (id);


--
-- Name: routing_decisions routing_decisions_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.routing_decisions
    ADD CONSTRAINT routing_decisions_pkey PRIMARY KEY (id);


--
-- Name: tool_calls tool_calls_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.tool_calls
    ADD CONSTRAINT tool_calls_pkey PRIMARY KEY (id);


--
-- Name: users users_email_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_email_key UNIQUE (email);


--
-- Name: users users_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_pkey PRIMARY KEY (id);


--
-- Name: workspaces workspaces_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.workspaces
    ADD CONSTRAINT workspaces_pkey PRIMARY KEY (id);


--
-- Name: cache_entri_workspa_3cb39d_idx; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX cache_entri_workspa_3cb39d_idx ON public.cache_entries USING btree (workspace_id, last_hit_at);


--
-- Name: cache_entries_workspace_id_f9bec4d3; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX cache_entries_workspace_id_f9bec4d3 ON public.cache_entries USING btree (workspace_id);


--
-- Name: cache_event_cache_t_2f5b2e_idx; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX cache_event_cache_t_2f5b2e_idx ON public.cache_events USING btree (cache_type, hit);


--
-- Name: cache_event_request_a28f4d_idx; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX cache_event_request_a28f4d_idx ON public.cache_events USING btree (request_run_id);


--
-- Name: cache_events_cache_entry_id_80119be5; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX cache_events_cache_entry_id_80119be5 ON public.cache_events USING btree (cache_entry_id);


--
-- Name: cache_events_request_run_id_5179e0fd; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX cache_events_request_run_id_5179e0fd ON public.cache_events USING btree (request_run_id);


--
-- Name: conversatio_workspa_c4bd00_idx; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX conversatio_workspa_c4bd00_idx ON public.conversations USING btree (workspace_id, updated_at);


--
-- Name: conversations_workspace_id_2b553b59; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX conversations_workspace_id_2b553b59 ON public.conversations USING btree (workspace_id);


--
-- Name: cost_events_model_call_id_e2fc260e; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX cost_events_model_call_id_e2fc260e ON public.cost_events USING btree (model_call_id);


--
-- Name: cost_events_provide_303a9b_idx; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX cost_events_provide_303a9b_idx ON public.cost_events USING btree (provider, model, created_at);


--
-- Name: cost_events_request_1502f2_idx; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX cost_events_request_1502f2_idx ON public.cost_events USING btree (request_run_id);


--
-- Name: cost_events_request_run_id_bd96995f; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX cost_events_request_run_id_bd96995f ON public.cost_events USING btree (request_run_id);


--
-- Name: document_ch_documen_53de58_idx; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX document_ch_documen_53de58_idx ON public.document_chunks USING btree (document_id);


--
-- Name: document_ch_embeddi_2bf246_idx; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX document_ch_embeddi_2bf246_idx ON public.document_chunks USING btree (embedding_id);


--
-- Name: document_chunks_document_id_c7107238; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX document_chunks_document_id_c7107238 ON public.document_chunks USING btree (document_id);


--
-- Name: documents_workspa_c99012_idx; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX documents_workspa_c99012_idx ON public.documents USING btree (workspace_id, source_type);


--
-- Name: documents_workspace_id_7fc67dcd; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX documents_workspace_id_7fc67dcd ON public.documents USING btree (workspace_id);


--
-- Name: messages_convers_3ebb41_idx; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX messages_convers_3ebb41_idx ON public.messages USING btree (conversation_id, created_at);


--
-- Name: messages_conversation_id_5ef638db; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX messages_conversation_id_5ef638db ON public.messages USING btree (conversation_id);


--
-- Name: model_calls_provide_1f3051_idx; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX model_calls_provide_1f3051_idx ON public.model_calls USING btree (provider, model, started_at);


--
-- Name: model_calls_request_5d608c_idx; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX model_calls_request_5d608c_idx ON public.model_calls USING btree (request_run_id);


--
-- Name: model_calls_request_run_id_5c69154d; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX model_calls_request_run_id_5c69154d ON public.model_calls USING btree (request_run_id);


--
-- Name: model_catal_provide_2ec481_idx; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX model_catal_provide_2ec481_idx ON public.model_catalog USING btree (provider, model_name);


--
-- Name: model_catalog_workspace_id_ec8a8122; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX model_catalog_workspace_id_ec8a8122 ON public.model_catalog USING btree (workspace_id);


--
-- Name: outbox_even_aggrega_d56a15_idx; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX outbox_even_aggrega_d56a15_idx ON public.outbox_events USING btree (aggregate_type, aggregate_id);


--
-- Name: outbox_even_status_315626_idx; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX outbox_even_status_315626_idx ON public.outbox_events USING btree (status, next_retry_at);


--
-- Name: outbox_events_request_run_id_7c824618; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX outbox_events_request_run_id_7c824618 ON public.outbox_events USING btree (request_run_id);


--
-- Name: quality_eve_rating__e0ac12_idx; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX quality_eve_rating__e0ac12_idx ON public.quality_events USING btree (rating_source, created_at);


--
-- Name: quality_eve_request_7a109c_idx; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX quality_eve_request_7a109c_idx ON public.quality_events USING btree (request_run_id);


--
-- Name: quality_events_request_run_id_7c4e9bfb; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX quality_events_request_run_id_7c4e9bfb ON public.quality_events USING btree (request_run_id);


--
-- Name: request_run_convers_ff0e14_idx; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX request_run_convers_ff0e14_idx ON public.request_runs USING btree (conversation_id, started_at);


--
-- Name: request_run_selecte_dcdedc_idx; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX request_run_selecte_dcdedc_idx ON public.request_runs USING btree (selected_provider, selected_model);


--
-- Name: request_run_status_0944c5_idx; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX request_run_status_0944c5_idx ON public.request_runs USING btree (status, started_at);


--
-- Name: request_runs_assistant_message_id_5a643989; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX request_runs_assistant_message_id_5a643989 ON public.request_runs USING btree (assistant_message_id);


--
-- Name: request_runs_conversation_id_348e3e7a; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX request_runs_conversation_id_348e3e7a ON public.request_runs USING btree (conversation_id);


--
-- Name: request_runs_user_message_id_39e5acc0; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX request_runs_user_message_id_39e5acc0 ON public.request_runs USING btree (user_message_id);


--
-- Name: routing_dec_request_a3f0de_idx; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX routing_dec_request_a3f0de_idx ON public.routing_decisions USING btree (request_run_id);


--
-- Name: routing_dec_router__65bdbe_idx; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX routing_dec_router__65bdbe_idx ON public.routing_decisions USING btree (router_type, created_at);


--
-- Name: routing_decisions_request_run_id_c7bf741e; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX routing_decisions_request_run_id_c7bf741e ON public.routing_decisions USING btree (request_run_id);


--
-- Name: tool_calls_request_791a07_idx; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX tool_calls_request_791a07_idx ON public.tool_calls USING btree (request_run_id);


--
-- Name: tool_calls_request_run_id_b0f45583; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX tool_calls_request_run_id_b0f45583 ON public.tool_calls USING btree (request_run_id);


--
-- Name: tool_calls_tool_se_efef53_idx; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX tool_calls_tool_se_efef53_idx ON public.tool_calls USING btree (tool_server, tool_name);


--
-- Name: users_email_0ea73cca_like; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX users_email_0ea73cca_like ON public.users USING btree (email varchar_pattern_ops);


--
-- Name: workspaces_user_id_eeb15d5c; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX workspaces_user_id_eeb15d5c ON public.workspaces USING btree (user_id);


--
-- Name: workspaces_user_id_f56024_idx; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX workspaces_user_id_f56024_idx ON public.workspaces USING btree (user_id);


--
-- Name: cache_entries cache_entries_workspace_id_f9bec4d3_fk_workspaces_id; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.cache_entries
    ADD CONSTRAINT cache_entries_workspace_id_f9bec4d3_fk_workspaces_id FOREIGN KEY (workspace_id) REFERENCES public.workspaces(id) DEFERRABLE INITIALLY DEFERRED;


--
-- Name: cache_events cache_events_cache_entry_id_80119be5_fk_cache_entries_id; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.cache_events
    ADD CONSTRAINT cache_events_cache_entry_id_80119be5_fk_cache_entries_id FOREIGN KEY (cache_entry_id) REFERENCES public.cache_entries(id) DEFERRABLE INITIALLY DEFERRED;


--
-- Name: cache_events cache_events_request_run_id_5179e0fd_fk_request_runs_id; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.cache_events
    ADD CONSTRAINT cache_events_request_run_id_5179e0fd_fk_request_runs_id FOREIGN KEY (request_run_id) REFERENCES public.request_runs(id) DEFERRABLE INITIALLY DEFERRED;


--
-- Name: conversations conversations_workspace_id_2b553b59_fk_workspaces_id; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.conversations
    ADD CONSTRAINT conversations_workspace_id_2b553b59_fk_workspaces_id FOREIGN KEY (workspace_id) REFERENCES public.workspaces(id) DEFERRABLE INITIALLY DEFERRED;


--
-- Name: cost_events cost_events_model_call_id_e2fc260e_fk_model_calls_id; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.cost_events
    ADD CONSTRAINT cost_events_model_call_id_e2fc260e_fk_model_calls_id FOREIGN KEY (model_call_id) REFERENCES public.model_calls(id) DEFERRABLE INITIALLY DEFERRED;


--
-- Name: cost_events cost_events_request_run_id_bd96995f_fk_request_runs_id; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.cost_events
    ADD CONSTRAINT cost_events_request_run_id_bd96995f_fk_request_runs_id FOREIGN KEY (request_run_id) REFERENCES public.request_runs(id) DEFERRABLE INITIALLY DEFERRED;


--
-- Name: document_chunks document_chunks_document_id_c7107238_fk_documents_id; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.document_chunks
    ADD CONSTRAINT document_chunks_document_id_c7107238_fk_documents_id FOREIGN KEY (document_id) REFERENCES public.documents(id) DEFERRABLE INITIALLY DEFERRED;


--
-- Name: documents documents_workspace_id_7fc67dcd_fk_workspaces_id; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.documents
    ADD CONSTRAINT documents_workspace_id_7fc67dcd_fk_workspaces_id FOREIGN KEY (workspace_id) REFERENCES public.workspaces(id) DEFERRABLE INITIALLY DEFERRED;


--
-- Name: messages messages_conversation_id_5ef638db_fk_conversations_id; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.messages
    ADD CONSTRAINT messages_conversation_id_5ef638db_fk_conversations_id FOREIGN KEY (conversation_id) REFERENCES public.conversations(id) DEFERRABLE INITIALLY DEFERRED;


--
-- Name: model_calls model_calls_request_run_id_5c69154d_fk_request_runs_id; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.model_calls
    ADD CONSTRAINT model_calls_request_run_id_5c69154d_fk_request_runs_id FOREIGN KEY (request_run_id) REFERENCES public.request_runs(id) DEFERRABLE INITIALLY DEFERRED;


--
-- Name: model_catalog model_catalog_workspace_id_ec8a8122_fk_workspaces_id; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.model_catalog
    ADD CONSTRAINT model_catalog_workspace_id_ec8a8122_fk_workspaces_id FOREIGN KEY (workspace_id) REFERENCES public.workspaces(id) DEFERRABLE INITIALLY DEFERRED;


--
-- Name: outbox_events outbox_events_request_run_id_7c824618_fk_request_runs_id; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.outbox_events
    ADD CONSTRAINT outbox_events_request_run_id_7c824618_fk_request_runs_id FOREIGN KEY (request_run_id) REFERENCES public.request_runs(id) DEFERRABLE INITIALLY DEFERRED;


--
-- Name: quality_events quality_events_request_run_id_7c4e9bfb_fk_request_runs_id; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.quality_events
    ADD CONSTRAINT quality_events_request_run_id_7c4e9bfb_fk_request_runs_id FOREIGN KEY (request_run_id) REFERENCES public.request_runs(id) DEFERRABLE INITIALLY DEFERRED;


--
-- Name: request_runs request_runs_assistant_message_id_5a643989_fk_messages_id; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.request_runs
    ADD CONSTRAINT request_runs_assistant_message_id_5a643989_fk_messages_id FOREIGN KEY (assistant_message_id) REFERENCES public.messages(id) DEFERRABLE INITIALLY DEFERRED;


--
-- Name: request_runs request_runs_conversation_id_348e3e7a_fk_conversations_id; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.request_runs
    ADD CONSTRAINT request_runs_conversation_id_348e3e7a_fk_conversations_id FOREIGN KEY (conversation_id) REFERENCES public.conversations(id) DEFERRABLE INITIALLY DEFERRED;


--
-- Name: request_runs request_runs_user_message_id_39e5acc0_fk_messages_id; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.request_runs
    ADD CONSTRAINT request_runs_user_message_id_39e5acc0_fk_messages_id FOREIGN KEY (user_message_id) REFERENCES public.messages(id) DEFERRABLE INITIALLY DEFERRED;


--
-- Name: routing_decisions routing_decisions_request_run_id_c7bf741e_fk_request_runs_id; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.routing_decisions
    ADD CONSTRAINT routing_decisions_request_run_id_c7bf741e_fk_request_runs_id FOREIGN KEY (request_run_id) REFERENCES public.request_runs(id) DEFERRABLE INITIALLY DEFERRED;


--
-- Name: tool_calls tool_calls_request_run_id_b0f45583_fk_request_runs_id; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.tool_calls
    ADD CONSTRAINT tool_calls_request_run_id_b0f45583_fk_request_runs_id FOREIGN KEY (request_run_id) REFERENCES public.request_runs(id) DEFERRABLE INITIALLY DEFERRED;


--
-- Name: workspaces workspaces_user_id_eeb15d5c_fk_users_id; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.workspaces
    ADD CONSTRAINT workspaces_user_id_eeb15d5c_fk_users_id FOREIGN KEY (user_id) REFERENCES public.users(id) DEFERRABLE INITIALLY DEFERRED;


--
-- PostgreSQL database dump complete
--

\unrestrict v8dYeD5gh9R6S7hcN7aGZao2YyWWWxzLF92dK6vA9DOl78cmskPDzq8AQBok47C

