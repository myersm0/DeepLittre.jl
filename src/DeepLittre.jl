module DeepLittre

using DBInterface
using LazyArtifacts
using SQLite
using Tables

include("types.jl")
export LittreDb, Entry, Sense, Citation, Locution, PartOfSpeech

include("queries.jl")
export entry, entries, senses, citations, locutions


end
