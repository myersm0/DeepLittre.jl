
struct LittreDb
	db::SQLite.DB
end

function Base.close(ldb::LittreDb)
	close(ldb.db)
end

function Base.show(io::IO, ldb::LittreDb)
	row = first(Tables.rowtable(DBInterface.execute(ldb.db, "SELECT count(*) AS n FROM entries")))
	print(io, "LittreDb(", row.n, " entries)")
end

function open(path::AbstractString)
	LittreDb(SQLite.DB(path))
end

function _query(db::LittreDb, sql::AbstractString, params = ())
	Tables.rowtable(DBInterface.execute(db.db, sql, params))
end

# --- entries ---

function _row_to_entry(row)
	Entry(
		row.entry_id,
		row.headword,
		row.homograph_index === missing ? nothing : row.homograph_index,
		PartOfSpeech(coalesce(row.pos, "")),
		coalesce(row.pronunciation, ""),
		coalesce(row.is_supplement, 0) == 1,
		coalesce(row.source_letter, ""),
	)
end

function entry(db::LittreDb, headword::AbstractString)
	rows = _query(db, "SELECT * FROM entries WHERE headword = ? COLLATE NOCASE", (headword,))
	length(rows) == 0 && error("no entry found for \"$headword\"")
	length(rows) > 1 && error("$(length(rows)) entries match \"$headword\"; use entries() to disambiguate")
	_row_to_entry(rows[1])
end

function entry(db::LittreDb, id::Symbol)
	rows = _query(db, "SELECT * FROM entries WHERE entry_id = ?", (String(id),))
	length(rows) == 0 && error("no entry with id :$id")
	_row_to_entry(rows[1])
end

function entries(db::LittreDb; headword::AbstractString = "", pos::AbstractString = "")
	clauses = String[]
	params = Any[]
	if headword != ""
		push!(clauses, "headword LIKE ? COLLATE NOCASE")
		push!(params, headword)
	end
	if pos != ""
		push!(clauses, "pos = ?")
		push!(params, pos)
	end
	query = "SELECT * FROM entries"
	if !isempty(clauses)
		query *= " WHERE " * join(clauses, " AND ")
	end
	query *= " ORDER BY headword"
	[_row_to_entry(row) for row in _query(db, query, params)]
end

# --- senses ---

function _row_to_sense(row)
	Sense(
		row.sense_id,
		row.entry_id,
		row.parent_sense_id === missing ? nothing : row.parent_sense_id,
		row.num === missing ? nothing : row.num,
		coalesce(row.sense_type, "sense"),
		coalesce(row.role, ""),
		coalesce(row.content_plain, ""),
		coalesce(row.indent_id, ""),
		coalesce(row.xml_id, ""),
		coalesce(row.depth, 0),
	)
end

function senses(db::LittreDb, entry::Entry)
	[_row_to_sense(row) for row in _query(db,
		"SELECT * FROM senses WHERE entry_id = ? ORDER BY sense_id",
		(entry.entry_id,))]
end

# --- citations ---

function _row_to_citation(row)
	Citation(
		row.citation_id,
		row.sense_id,
		coalesce(row.text_plain, ""),
		coalesce(row.author, ""),
		coalesce(row.resolved_author, ""),
		coalesce(row.reference, ""),
	)
end

function citations(db::LittreDb, entry::Entry)
	[_row_to_citation(row) for row in _query(db,
		"""
		SELECT c.* FROM citations c
		JOIN senses s ON c.sense_id = s.sense_id
		WHERE s.entry_id = ?
		ORDER BY c.citation_id
		""",
		(entry.entry_id,))]
end

function citations(db::LittreDb, sense::Sense)
	[_row_to_citation(row) for row in _query(db,
		"SELECT * FROM citations WHERE sense_id = ? ORDER BY citation_id",
		(sense.sense_id,))]
end

function citations(db::LittreDb; author::AbstractString = "")
	author == "" && error("specify author keyword argument")
	[_row_to_citation(row) for row in _query(db,
		"SELECT * FROM citations WHERE resolved_author LIKE ? COLLATE NOCASE ORDER BY citation_id",
		(author,))]
end

# --- locutions ---

function _row_to_locution(row)
	Locution(
		row.sense_id,
		row.canonical_form,
		coalesce(row.content_plain, ""),
	)
end

function locutions(db::LittreDb, entry::Entry)
	[_row_to_locution(row) for row in _query(db,
		"""
		SELECT l.sense_id, l.canonical_form, s.content_plain
		FROM locutions l
		JOIN senses s ON l.sense_id = s.sense_id
		WHERE s.entry_id = ?
		ORDER BY l.sense_id
		""",
		(entry.entry_id,))]
end

function locutions(db::LittreDb; pattern::AbstractString = "")
	pattern == "" && error("specify pattern keyword argument")
	[_row_to_locution(row) for row in _query(db,
		"""
		SELECT l.sense_id, l.canonical_form, s.content_plain
		FROM locutions l
		JOIN senses s ON l.sense_id = s.sense_id
		WHERE l.canonical_form LIKE ? COLLATE NOCASE
		ORDER BY l.canonical_form
		""",
		(pattern,))]
end
