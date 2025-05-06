-- Create the friendly_id_slugs table
CREATE TABLE friendly_id_slugs (
  id BIGSERIAL PRIMARY KEY,
  slug VARCHAR NOT NULL,
  sluggable_id INTEGER NOT NULL,
  sluggable_type VARCHAR(50),
  scope VARCHAR,
  created_at TIMESTAMP
);

-- Add indexes
CREATE INDEX index_friendly_id_slugs_on_sluggable_type_and_sluggable_id ON friendly_id_slugs (sluggable_type, sluggable_id);
CREATE INDEX index_friendly_id_slugs_on_slug_and_sluggable_type ON friendly_id_slugs (slug, sluggable_type);
CREATE UNIQUE INDEX index_friendly_id_slugs_on_slug_and_sluggable_type_and_scope ON friendly_id_slugs (slug, sluggable_type, scope);
