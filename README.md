# DeepLittre

[![Build Status](https://github.com/myersm0/DeepLittre.jl/actions/workflows/CI.yml/badge.svg?branch=main)](https://github.com/myersm0/DeepLittre.jl/actions/workflows/CI.yml?query=branch%3Amain)

A Julia query interface to the [Deep-Littré](https://github.com/myersm0/deep-littre) structured edition of Émile Littré's *Dictionnaire de la langue française* (1872–1877).

> Status: Very early development. Check back soon.

## Installation

```julia
using Pkg
Pkg.add(url = "https://github.com/myersm0/DeepLittre.jl")
```

## Quick start

```julia
using DeepLittre

db = DeepLittre.open()  # downloads the database artifact on first use

e = entry(db, "ENVIE")
senses(db, e)
citations(db, e)
locutions(db, e)

entries(db, headword="ENV%")
citations(db, author="MOLIÈRE")
locutions(db, pattern="%panneau%")
```

## Data

The underlying database is built by the [deep-littre](https://github.com/TODO/deep-littre) pipeline from François Gannaz's [XMLittré](https://bitbucket.org/Mytskine/xmlittre-data) digitization of Littré's dictionary.

## License

Code: MIT. See [LICENSE](LICENSE).

Data (distributed as an artifact): [CC-BY-SA 4.0](https://creativecommons.org/licenses/by-sa/4.0/), following the upstream [CC-BY-SA 3.0](https://creativecommons.org/licenses/by-sa/3.0/) license of XMLittré.
