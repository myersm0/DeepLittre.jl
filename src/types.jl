const pos_labels = Dict(
	"s. f." => "substantif féminin",
	"s. m." => "substantif masculin",
	"v. a." => "verbe actif",
	"v. n." => "verbe neutre",
	"v. réfl." => "verbe réfléchi",
	"adj." => "adjectif",
	"adv." => "adverbe",
	"prép." => "préposition",
	"conj." => "conjonction",
	"interj." => "interjection",
	"art." => "article",
	"pron." => "pronom",
	"part." => "participe",
)

struct PartOfSpeech
	raw::String
end

function Base.show(io::IO, pos::PartOfSpeech)
	label = get(pos_labels, pos.raw, pos.raw)
	if label == pos.raw
		print(io, pos.raw)
	else
		print(io, label, " (", pos.raw, ")")
	end
end

Base.:(==)(a::PartOfSpeech, b::PartOfSpeech) = a.raw == b.raw
Base.hash(a::PartOfSpeech, h::UInt) = hash(a.raw, h)

struct Entry
	entry_id::String
	headword::String
	homograph_index::Union{Int, Nothing}
	pos::PartOfSpeech
	pronunciation::String
	is_supplement::Bool
	source_letter::String
end

function Base.show(io::IO, entry::Entry)
	print(io, entry.headword, " — ", entry.pos)
	entry.pronunciation != "" && print(io, " [", entry.pronunciation, "]")
	entry.homograph_index !== nothing && print(io, " (", entry.homograph_index, ")")
	entry.is_supplement && print(io, " (supplement)")
end

struct Sense
	sense_id::Int
	entry_id::String
	parent_sense_id::Union{Int, Nothing}
	num::Union{Int, Nothing}
	sense_type::String
	role::String
	definition::String
	indent_id::String
	xml_id::String
	depth::Int
end

function Base.show(io::IO, sense::Sense)
	sense.num !== nothing && print(io, sense.num, ". ")
	text = length(sense.definition) > 80 ? first(sense.definition, 77) * "…" : sense.definition
	print(io, text)
	sense.role != "" && print(io, " [", sense.role, "]")
end

struct Citation
	citation_id::Int
	sense_id::Int
	text::String
	author::String
	resolved_author::String
	reference::String
end

function Base.show(io::IO, citation::Citation)
	author = citation.resolved_author != "" ? citation.resolved_author : citation.author
	text = length(citation.text) > 60 ? first(citation.text, 57) * "…" : citation.text
	print(io, author, ": ", text)
end

struct Locution
	sense_id::Int
	canonical_form::String
	definition::String
end

function Base.show(io::IO, locution::Locution)
	print(io, locution.canonical_form)
	if locution.definition != ""
		text = length(locution.definition) > 60 ? first(locution.definition, 57) * "…" : locution.definition
		print(io, " — ", text)
	end
end
