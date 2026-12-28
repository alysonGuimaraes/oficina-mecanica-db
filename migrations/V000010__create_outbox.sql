-- Version 10: outbox. Messages waiting to be sent by the notification function.
-- The API writes a row in the same transaction as the business change. The function sends each pending
-- row and marks it as sent. Delivery is at least once: a crash after a successful send can send it again.
CREATE TABLE "outbox" (
    "Id" uuid NOT NULL,
    "Channel" integer NOT NULL,
    "Recipient" varchar(254) NOT NULL,
    "Subject" varchar(200) NOT NULL,
    "Body" text NOT NULL,
    "Sent" boolean NOT NULL DEFAULT false,
    "SentAt" timestamptz NULL,
    "Attempts" integer NOT NULL DEFAULT 0,
    "NextAttemptAt" timestamptz NOT NULL DEFAULT now(),
    "LastError" text NULL,
    "CreatedAt" timestamptz NOT NULL DEFAULT now(),
    CONSTRAINT "PK_outbox" PRIMARY KEY ("Id")
);

-- Partial index: the function only looks at rows that still need to be sent.
CREATE INDEX "IX_outbox_pending" ON "outbox" ("NextAttemptAt") WHERE "Sent" = false;

COMMENT ON COLUMN "outbox"."Channel" IS 'Enum: 1-EMAIL';
