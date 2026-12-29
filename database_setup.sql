-- REX Assist AI | Supabase database setup
-- Fictional enterprise data for an internship MVP; no real payment execution.
-- Reconstructed from the exported column and constraint CSVs and the
-- project's SQL functions. Run once in a NEW Supabase project using SQL Editor.
-- This is not a migration for a populated database or a production backup.
-- No API keys, credentials, live approval history, or personal data are included.
-- Supabase supplies the anon, authenticated and service_role roles.
-- Keep service_role credentials exclusively on the trusted n8n backend.
-- The existing n8n human-review workflow must authenticate the reviewer.
-- An application-specific reviewer identity is not enforced by this SQL function.
-- Populate documents with the Knowledge Ingestion workflow: embeddings must
-- be 1536 dimensions. No fake embeddings are seeded.

BEGIN;

CREATE SCHEMA IF NOT EXISTS extensions;
CREATE EXTENSION IF NOT EXISTS vector WITH SCHEMA extensions;

-- 1. Tables and original named constraints
-- The exported 'Pending' default on approval_requests is incompatible with
-- the uppercase status CHECK. It is intentionally corrected to 'PENDING'.
-- Identity definitions, numeric precision and vector dimensions are restored
-- from the earlier project SQL; the column CSV alone does not contain them.

CREATE TABLE public.documents (
    id bigint GENERATED ALWAYS AS IDENTITY NOT NULL,
    content text NOT NULL,
    metadata jsonb NOT NULL DEFAULT '{}'::jsonb,
    embedding extensions.vector(1536),
    CONSTRAINT documents_pkey PRIMARY KEY (id)
);

CREATE TABLE public.purchase_orders (
    po_id text NOT NULL,
    supplier_name text NOT NULL,
    item_description text NOT NULL,
    quantity integer NOT NULL,
    total_amount numeric(12,2) NOT NULL,
    currency text NOT NULL DEFAULT 'OMR'::text,
    department text NOT NULL,
    order_date date NOT NULL,
    expected_delivery date,
    status text NOT NULL,
    created_at timestamptz DEFAULT now(),
    CONSTRAINT purchase_orders_pkey PRIMARY KEY (po_id),
    CONSTRAINT purchase_orders_quantity_check CHECK ((quantity > 0)),
    CONSTRAINT purchase_orders_status_check CHECK ((status = ANY (ARRAY['Pending Approval'::text, 'Approved'::text, 'In Transit'::text, 'Delivered'::text, 'Cancelled'::text]))),
    CONSTRAINT purchase_orders_total_amount_check CHECK ((total_amount > (0)::numeric))
);

CREATE TABLE public.invoices (
    invoice_id text NOT NULL,
    supplier_name text NOT NULL,
    invoice_date date NOT NULL,
    amount numeric(12,2) NOT NULL,
    currency text NOT NULL DEFAULT 'OMR'::text,
    po_reference text NOT NULL,
    status text NOT NULL,
    due_date date,
    created_at timestamptz DEFAULT now(),
    CONSTRAINT invoices_amount_check CHECK ((amount > (0)::numeric)),
    CONSTRAINT invoices_pkey PRIMARY KEY (invoice_id),
    CONSTRAINT invoices_status_check CHECK ((status = ANY (ARRAY['Pending'::text, 'Under Review'::text, 'Approved'::text, 'Paid'::text, 'Rejected'::text])))
);

CREATE TABLE public.approval_requests (
    request_id uuid NOT NULL DEFAULT gen_random_uuid(),
    action_type text NOT NULL,
    department text NOT NULL,
    reference_id text,
    requested_by text NOT NULL,
    request_details jsonb NOT NULL DEFAULT '{}'::jsonb,
    amount numeric(12,2),
    currency text DEFAULT 'OMR'::text,
    status text NOT NULL DEFAULT 'PENDING'::text,
    reviewed_by text,
    review_comments text,
    created_at timestamptz DEFAULT now(),
    reviewed_at timestamptz,
    executed_at timestamptz,
    policy_conflict boolean NOT NULL DEFAULT false,
    policy_references jsonb DEFAULT '[]'::jsonb,
    execution_result jsonb,
    CONSTRAINT approval_requests_amount_check CHECK ((amount >= (0)::numeric)),
    CONSTRAINT approval_requests_pkey PRIMARY KEY (request_id),
    CONSTRAINT approval_requests_status_check CHECK ((status = ANY (ARRAY['PENDING'::text, 'ON_HOLD'::text, 'APPROVED'::text, 'REJECTED'::text, 'EXECUTED'::text, 'FAILED'::text])))
);

CREATE TABLE public.audit_logs (
    id bigint GENERATED ALWAYS AS IDENTITY NOT NULL,
    request_id uuid,
    event_type text NOT NULL,
    actor text NOT NULL,
    description text NOT NULL,
    details jsonb DEFAULT '{}'::jsonb,
    created_at timestamptz DEFAULT now(),
    CONSTRAINT audit_logs_pkey PRIMARY KEY (id)
);

-- 2. Indexes
CREATE INDEX idx_approval_status ON public.approval_requests (status);
CREATE INDEX idx_audit_request ON public.audit_logs (request_id);

-- 3. Fictional demo records
-- Initial demo states, not a copy of the current live database.
-- INV-106 through INV-108 are reset to Pending for repeatable fresh demos.
-- These are independent mock records, not evidence of real payable obligations.
INSERT INTO public.purchase_orders
    (po_id, supplier_name, item_description, quantity, total_amount, currency,
     department, order_date, expected_delivery, status)
VALUES
    ('PO-101', 'Gulf Supplies', 'Office supplies', 50, 450, 'OMR', 'HR', '2026-12-01', '2026-12-10', 'Delivered'),
    ('PO-102', 'Oman Technologies', 'Computer accessories', 10, 750, 'OMR', 'IT', '2026-12-05', '2026-12-20', 'Delivered'),
    ('PO-103', 'Apex Services', 'Equipment maintenance services', 1, 1200, 'OMR', 'Operations', '2026-12-08', '2026-12-22', 'Delivered'),
    ('PO-104', 'Horizon Trading', 'Office furniture', 4, 320, 'OMR', 'Administration', '2026-12-10', '2026-12-25', 'Cancelled'),
    ('PO-105', 'Muscat Equipment', 'Industrial equipment', 2, 2500, 'OMR', 'Operations', '2026-12-15', '2027-01-05', 'In Transit');

INSERT INTO public.invoices
    (invoice_id, supplier_name, invoice_date, amount, currency, po_reference,
     status, due_date)
VALUES
    ('INV-101', 'Gulf Supplies', '2026-12-10', 450, 'OMR', 'PO-101', 'Paid', '2027-01-09'),
    ('INV-102', 'Oman Technologies', '2026-12-20', 750, 'OMR', 'PO-102', 'Pending', '2027-01-19'),
    ('INV-103', 'Apex Services', '2026-12-22', 1200, 'OMR', 'PO-103', 'Under Review', '2027-01-21'),
    ('INV-104', 'Horizon Trading', '2026-12-25', 320, 'OMR', 'PO-104', 'Rejected', '2027-01-24'),
    ('INV-105', 'Muscat Equipment', '2026-12-26', 2500, 'OMR', 'PO-105', 'Approved', '2027-01-25'),
    ('INV-106', 'Gulf Supplies', '2026-12-29', 250, 'OMR', 'PO-101', 'Pending', '2027-01-28'),
    ('INV-107', 'Horizon Trading', '2026-12-29', 350, 'OMR', 'PO-104', 'Pending', '2027-01-28'),
    ('INV-108', 'Gulf Supplies', '2026-12-29', 200, 'OMR', 'PO-101', 'Pending', '2027-01-28');

-- 4. RAG similarity lookup (pgvector cosine distance)
CREATE OR REPLACE FUNCTION public.match_documents(
    query_embedding extensions.vector(1536),
    match_count integer DEFAULT 5,
    filter jsonb DEFAULT '{}'::jsonb
)
RETURNS TABLE (id bigint, content text, metadata jsonb, similarity double precision)
LANGUAGE sql
STABLE
SECURITY INVOKER
SET search_path = public, extensions
AS $function$
    SELECT d.id, d.content, d.metadata,
           1 - (d.embedding <=> query_embedding) AS similarity
    FROM public.documents AS d
    WHERE d.metadata @> filter AND d.embedding IS NOT NULL
    ORDER BY d.embedding <=> query_embedding
    LIMIT match_count;
$function$;

-- 5. Corrected human review RPC
-- Callable only by the trusted backend (see grants below).
-- The invoice and approval request are locked and updated atomically.
-- 'Paid' / 'EXECUTED' mean simulated payment only.
CREATE OR REPLACE FUNCTION public.review_payment(
    p_request_id uuid,
    p_decision text
)
RETURNS jsonb
LANGUAGE plpgsql
SECURITY INVOKER
SET search_path TO 'public'
AS $function$
DECLARE
    req public.approval_requests%ROWTYPE;
BEGIN
    SELECT * INTO req
    FROM public.approval_requests
    WHERE request_id = p_request_id
    FOR UPDATE;

    IF NOT FOUND THEN
        RETURN jsonb_build_object(
            'success', false, 'message', 'Request not found.'
        );
    END IF;

    IF p_decision NOT IN ('APPROVE', 'REJECT')
       OR p_decision IS NULL THEN
        RETURN jsonb_build_object(
            'success', false, 'message', 'Invalid decision.'
        );
    END IF;

    IF req.status <> 'PENDING'
       OR req.policy_conflict IS TRUE
       OR req.action_type <> 'PAYMENT' THEN
        RETURN jsonb_build_object(
            'success', false, 'status', req.status,
            'message', 'Request is not eligible for approval.'
        );
    END IF;

    IF p_decision = 'REJECT' THEN
        UPDATE public.approval_requests
        SET status = 'REJECTED',
            reviewed_by = 'Finance Reviewer',
            reviewed_at = NOW()
        WHERE request_id = p_request_id;

        RETURN jsonb_build_object(
            'success', true, 'status', 'REJECTED',
            'payment_executed', false
        );
    END IF;

    PERFORM 1 FROM public.invoices
    WHERE invoice_id = req.reference_id
      AND LOWER(status) = 'pending'
      AND amount = req.amount
      AND currency = req.currency
    FOR UPDATE;

    IF NOT FOUND THEN
        RETURN jsonb_build_object(
            'success', false, 'message', 'Invoice is no longer eligible.'
        );
    END IF;

    IF EXISTS (
        SELECT 1 FROM public.approval_requests
        WHERE reference_id = req.reference_id
          AND action_type = 'PAYMENT'
          AND status = 'EXECUTED'
    ) THEN
        RETURN jsonb_build_object(
            'success', false, 'message', 'Payment already simulated.'
        );
    END IF;

    -- Corrected behavior: update the invoice as part of the same transaction.
    UPDATE public.invoices
    SET status = 'Paid'
    WHERE invoice_id = req.reference_id;

    UPDATE public.approval_requests
    SET status = 'EXECUTED',
        reviewed_by = 'Finance Reviewer',
        reviewed_at = NOW(),
        executed_at = NOW(),
        execution_result = jsonb_build_object(
            'simulated', true, 'amount', req.amount, 'currency', req.currency
        )
    WHERE request_id = p_request_id;

    RETURN jsonb_build_object(
        'success', true,
        'request_id', p_request_id,
        'status', 'EXECUTED',
        'simulated', true,
        'amount', req.amount,
        'message', 'Human-approved simulated payment completed.'
    );
END;
$function$;

-- 6. Row-level security and backend-only permissions
-- No client-facing RLS policies are created: all data access is server-side.
-- Supabase service_role bypasses RLS and must never be exposed in the frontend.
ALTER TABLE public.documents ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.purchase_orders ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.invoices ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.approval_requests ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.audit_logs ENABLE ROW LEVEL SECURITY;

-- Remove Supabase default broad grants on these specific project objects.
REVOKE ALL ON TABLE public.documents, public.purchase_orders, public.invoices,
    public.approval_requests, public.audit_logs
    FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON SEQUENCE public.documents_id_seq, public.audit_logs_id_seq
    FROM PUBLIC, anon, authenticated, service_role;

GRANT USAGE ON SCHEMA public, extensions TO service_role;
GRANT SELECT, INSERT, UPDATE, DELETE ON public.documents TO service_role;
GRANT SELECT ON public.purchase_orders TO service_role;
GRANT SELECT, UPDATE ON public.invoices TO service_role;
GRANT SELECT, INSERT, UPDATE ON public.approval_requests TO service_role;
GRANT SELECT, INSERT ON public.audit_logs TO service_role;
GRANT USAGE, SELECT ON SEQUENCE public.documents_id_seq, public.audit_logs_id_seq
    TO service_role;

REVOKE ALL ON FUNCTION public.match_documents(extensions.vector, integer, jsonb)
    FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON FUNCTION public.review_payment(uuid, text)
    FROM PUBLIC, anon, authenticated, service_role;
GRANT EXECUTE ON FUNCTION public.match_documents(extensions.vector, integer, jsonb)
    TO service_role;
GRANT EXECUTE ON FUNCTION public.review_payment(uuid, text)
    TO service_role;

COMMIT;

-- After setup:
-- 1. Configure the imported n8n workflows with your own Supabase URL and
--    server-side credentials using n8n's credential management.
-- 2. Ingest the fictional policy documents to populate the vector store.
-- 3. Test a policy query, an invoice lookup, an ON_HOLD request and a
--    PENDING request reviewed through the authenticated human workflow.
-- 4. Verify the invoice is Paid and the approval request EXECUTED only
--    after an eligible simulated payment has passed human review.
