-- Database schema (structure only, no data) of the dispatch backend used in the experiments.
-- Generated from a PostgreSQL 17 dump; only the tables read or written by the dispatch service
-- are included (patients, ambulances, calls) together with the status-notification trigger.
-- The legacy tables of the earlier application version and all rows are intentionally omitted.
-- Apply to an empty database:  psql "$DATABASE_URL" -f db/schema.sql

--
-- Name: notify_ambulance_status(); Type: FUNCTION; Schema: public; Owner: -
--

CREATE FUNCTION public.notify_ambulance_status() RETURNS trigger
    LANGUAGE plpgsql
    AS $$
BEGIN
    IF NEW.operational_status IS DISTINCT FROM OLD.operational_status THEN
        PERFORM pg_notify('ambulance_status_channel', json_build_object(
            'ambulance_id', NEW.ambulance_id, 'status', NEW.operational_status)::text);
    END IF;
    RETURN NEW;
END;
$$;

--
-- Name: ambulances; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.ambulances (
    ambulance_id integer NOT NULL,
    driver_name text,
    latitude double precision,
    longitude double precision,
    operational_status text DEFAULT 'AVAILABLE'::text NOT NULL,
    fleet_category text DEFAULT 'PSC'::text NOT NULL,
    updated_at timestamp with time zone
);

--
-- Name: ambulances_ambulance_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.ambulances_ambulance_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;

--
-- Name: ambulances_ambulance_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.ambulances_ambulance_id_seq OWNED BY public.ambulances.ambulance_id;

--
-- Name: calls; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.calls (
    call_id integer NOT NULL,
    patient_id integer NOT NULL,
    assigned_ambulance_id integer,
    patient_latitude double precision,
    patient_longitude double precision,
    service_type text,
    condition text,
    call_status text NOT NULL,
    called_at timestamp with time zone,
    created_at timestamp with time zone,
    updated_at timestamp with time zone
);

--
-- Name: calls_call_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.calls_call_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;

--
-- Name: calls_call_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.calls_call_id_seq OWNED BY public.calls.call_id;

--
-- Name: patients; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.patients (
    patient_id integer NOT NULL,
    name text NOT NULL
);

--
-- Name: patients_patient_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.patients_patient_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;

--
-- Name: patients_patient_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.patients_patient_id_seq OWNED BY public.patients.patient_id;

--
-- Name: ambulances ambulance_id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.ambulances ALTER COLUMN ambulance_id SET DEFAULT nextval('public.ambulances_ambulance_id_seq'::regclass);

--
-- Name: calls call_id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.calls ALTER COLUMN call_id SET DEFAULT nextval('public.calls_call_id_seq'::regclass);

--
-- Name: patients patient_id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.patients ALTER COLUMN patient_id SET DEFAULT nextval('public.patients_patient_id_seq'::regclass);

--
-- Name: ambulances ambulances_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.ambulances
    ADD CONSTRAINT ambulances_pkey PRIMARY KEY (ambulance_id);

--
-- Name: calls calls_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.calls
    ADD CONSTRAINT calls_pkey PRIMARY KEY (call_id);

--
-- Name: patients patients_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.patients
    ADD CONSTRAINT patients_pkey PRIMARY KEY (patient_id);

--
-- Name: ambulances ambulance_status_notify; Type: TRIGGER; Schema: public; Owner: -
--

CREATE TRIGGER ambulance_status_notify AFTER UPDATE ON public.ambulances FOR EACH ROW EXECUTE FUNCTION public.notify_ambulance_status();

--
-- Name: calls calls_assigned_ambulance_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.calls
    ADD CONSTRAINT calls_assigned_ambulance_id_fkey FOREIGN KEY (assigned_ambulance_id) REFERENCES public.ambulances(ambulance_id);

--
-- Name: calls calls_patient_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.calls
    ADD CONSTRAINT calls_patient_id_fkey FOREIGN KEY (patient_id) REFERENCES public.patients(patient_id);
