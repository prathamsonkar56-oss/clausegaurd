-- ClauseGuard database schema (Phase 1)
-- Run with:  npm run db:init   (creates the database AND these tables)
-- Or manually: create the database, run "USE clauseguard;" and then run this file.
--
-- DELETE POLICY (intentional):
--   findings.contract_id -> contracts.id uses ON DELETE CASCADE.
--   Deleting a contract automatically deletes its findings, so no orphan findings remain.
--
-- DUPLICATE POLICY (intentional):
--   UNIQUE (contract_id, clause_category) means a contract can have only ONE finding per
--   clause category. Re-scanning updates the existing finding instead of adding a new one.

CREATE TABLE IF NOT EXISTS contracts (
  id                INT UNSIGNED NOT NULL AUTO_INCREMENT,
  title             VARCHAR(200) NOT NULL,
  counterparty      VARCHAR(200) NOT NULL,
  contract_type     ENUM('Vendor Agreement','Service Agreement','Employment Agreement',
                         'Non-Disclosure Agreement','Partnership Agreement','Other') NOT NULL,
  contract_text     MEDIUMTEXT NOT NULL,
  effective_date    DATE NULL,
  expiration_date   DATE NULL,
  review_status     ENUM('Draft','In Review','Ready for Internal Review','Archived')
                    NOT NULL DEFAULT 'Draft',
  assigned_reviewer VARCHAR(120) NULL,
  created_at        TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  updated_at        TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  last_scanned_at   DATETIME NULL,
  PRIMARY KEY (id),
  INDEX idx_contracts_status (review_status),
  INDEX idx_contracts_type (contract_type),
  INDEX idx_contracts_updated (updated_at),
  INDEX idx_contracts_title (title)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS findings (
  id                INT UNSIGNED NOT NULL AUTO_INCREMENT,
  contract_id       INT UNSIGNED NOT NULL,
  clause_category   ENUM('Confidentiality','Termination','Data Protection',
                         'Governing Law','Liability','Renewal') NOT NULL,
  detection_status  ENUM('Present','Not Detected','Manual Review') NOT NULL,
  severity          ENUM('High','Medium','Low') NOT NULL,
  matched_keywords  VARCHAR(500) NOT NULL DEFAULT '',
  explanation       TEXT NOT NULL,
  suggested_action  TEXT NOT NULL,
  workflow_status   ENUM('Open','In Progress','Resolved','Accepted Risk')
                    NOT NULL DEFAULT 'Open',
  reviewer_comment  TEXT NULL,
  assigned_reviewer VARCHAR(120) NULL,
  created_at        TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  updated_at        TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (id),
  UNIQUE KEY uq_finding_contract_category (contract_id, clause_category),
  INDEX idx_findings_severity (severity),
  INDEX idx_findings_workflow (workflow_status),
  CONSTRAINT fk_findings_contract FOREIGN KEY (contract_id)
    REFERENCES contracts (id) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
