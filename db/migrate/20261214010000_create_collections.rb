# A collection is one set of compulsory routines for one competition group: Junior B performs the
# IWUF 1st compulsory routines, Junior C the IWUF elementary routines. The two sets share routine names
# (长拳, 刀术 …), so a routine's slug only has to be unique within its collection.
class CreateCollections < ActiveRecord::Migration[8.1]
  def up
    create_table :collections do |t|
      t.string :slug, null: false
      t.string :letter, null: false # the group: "B" shows as B组 · Junior B
      t.string :name_en, null: false # the set: "IWUF 1st Compulsory Routines"
      t.string :name_id, null: false
      t.string :source, null: false # the book, as movement references cite it
      t.string :ages # e.g. "12–14", as the group's competition rules set it
      t.integer :position, default: 0, null: false
      t.timestamps
    end
    add_index :collections, :slug, unique: true

    add_reference :routines, :collection, foreign_key: true, index: false
    # Every routine so far comes from the Junior B book
    execute <<~SQL
      INSERT INTO collections (slug, letter, name_en, name_id, source, position, created_at, updated_at)
      VALUES ('junior-b', 'B', 'IWUF 1st Compulsory Routines', 'Rangkaian Wajib IWUF ke-1', 'IWUF 1st Compulsory Routines (B Junior)', 1, now(), now());
      UPDATE routines SET collection_id = (SELECT id FROM collections WHERE slug = 'junior-b');
    SQL
    change_column_null :routines, :collection_id, false

    remove_index :routines, :slug
    add_index :routines, %i[collection_id slug], unique: true
  end

  def down
    remove_index :routines, %i[collection_id slug]
    add_index :routines, :slug, unique: true
    remove_reference :routines, :collection, foreign_key: true, index: false
    drop_table :collections
  end
end
