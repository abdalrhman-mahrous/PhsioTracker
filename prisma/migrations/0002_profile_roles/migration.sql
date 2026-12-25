BEGIN;

-- Fix each profile's role and require it to match the account, even on updates.
CREATE UNIQUE INDEX users_id_role_key ON users(id, role);

ALTER TABLE patients
    ADD COLUMN role "Role" NOT NULL DEFAULT 'PATIENT' CHECK (role = 'PATIENT'),
    DROP CONSTRAINT patients_user_id_fkey,
    ADD CONSTRAINT patients_user_id_role_fkey FOREIGN KEY (user_id, role)
        REFERENCES users(id, role) ON DELETE RESTRICT ON UPDATE RESTRICT;
CREATE UNIQUE INDEX patients_user_id_role_key ON patients(user_id, role);

ALTER TABLE doctors
    ADD COLUMN role "Role" NOT NULL DEFAULT 'DOCTOR' CHECK (role = 'DOCTOR'),
    DROP CONSTRAINT doctors_user_id_fkey,
    ADD CONSTRAINT doctors_user_id_role_fkey FOREIGN KEY (user_id, role)
        REFERENCES users(id, role) ON DELETE RESTRICT ON UPDATE RESTRICT;
CREATE UNIQUE INDEX doctors_user_id_role_key ON doctors(user_id, role);

COMMIT;
