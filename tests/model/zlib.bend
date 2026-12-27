import Base
import ../../model/Zlib.bend as Zlib

def Bytes() -> Data:
  Maybe<&2, +List<U32>>

# "abc" as node:zlib writes it at level 0.
def stored() -> {Zlib.stored([97, 98, 99])
    == [120, 1, 1, 3, 0, 252, 255, 97, 98, 99, 2, 77, 1, 39] : +List<U32>}:
  {==}

def stored_back() -> {Zlib.inflate([120, 1, 1, 3, 0, 252, 255, 97, 98, 99, 2, 77, 1, 39]) == Some{[97, 98, 99]} : Bytes()}:
  {==}

def empty() -> {Zlib.inflate(Zlib.stored([])) == Some{[]} : Bytes()}:
  {==}

# The law at a concrete list.
def law_applies() -> {Zlib.inflate(Zlib.stored([0, 255])) == Some{[0, 255]} : Bytes()}:
  Zlib.round_trip([0, 255], {==})

def bytes_apply() -> {Zlib.bytes(Zlib.stored([0, 255]), True{}) == True{} : Bool}:
  Zlib.stored_bytes([0, 255], {==})

# A full block closes and the next byte opens the last one. The length says
# 65535 here whatever the block holds.
def splits() -> {Zlib.blocks([7], Word.not(16n, Word.zero(16n)), True{}, [6, 5], [9])
    == [0, 255, 255, 0, 0, 5, 6, 1, 1, 0, 254, 255, 7, 9] : +List<U32>}:
  {==}

# "abc" in two stored blocks.
def two_blocks() -> {Zlib.inflate([120, 1, 0, 1, 0, 254, 255, 97, 1, 2, 0, 253, 255, 98, 99,
    2, 77, 1, 39]) == Some{[97, 98, 99]} : Bytes()}:
  {==}

# A fixed-Huffman block with an overlapping copy, from node:zlib.
def fixed() -> {Zlib.inflate([120, 1, 75, 76, 74, 78, 132, 33, 0, 29, 224, 4, 153])
    == Some{[97, 98, 99, 97, 98, 99, 97, 98, 99, 97, 98, 99]} : Bytes()}:
  {==}

# A dynamic-Huffman block, from node:zlib.
def dynamic() -> {Zlib.inflate(
    [120, 1, 5, 193, 1, 1, 0, 0, 0, 128, 144, 173, 249, 63, 34, 74, 34, 9, 202, 80, 14,
      7, 160])
      == Some{
        [97, 97, 98, 97, 98, 97, 98, 98, 97, 98, 97, 98, 97, 98, 98, 98, 98, 97, 97, 98]} : Bytes()}:
  {==}

# Trailing bytes are ignored, but must be bytes.
def trailing() -> {Zlib.inflate([120, 1, 1, 0, 0, 255, 255, 0, 0, 0, 1, 7, 7]) == Some{[]} : Bytes()}:
  {==}

def trailing_illegal() -> {Zlib.inflate([120, 1, 1, 0, 0, 255, 255, 0, 0, 0, 1, 256]) == None{} : Bytes()}:
  {==}

# Rejected: not a byte, bad header check, preset dictionary, bad length check,
# reserved block type, wrong checksum, cut trailer, nothing at all.
def not_a_byte() -> {Zlib.inflate([376, 1, 1, 0, 0, 255, 255, 0, 0, 0, 1]) == None{} : Bytes()}:
  {==}

def bad_header() -> {Zlib.inflate([120, 2, 1, 0, 0, 255, 255, 0, 0, 0, 1]) == None{} : Bytes()}:
  {==}

def dictionary() -> {Zlib.inflate([120, 32, 1, 0, 0, 255, 255, 0, 0, 0, 1]) == None{} : Bytes()}:
  {==}

def bad_length() -> {Zlib.inflate([120, 1, 1, 0, 0, 255, 254, 0, 0, 0, 1]) == None{} : Bytes()}:
  {==}

def reserved() -> {Zlib.inflate([120, 1, 7, 0, 0, 255, 255, 0, 0, 0, 1]) == None{} : Bytes()}:
  {==}

def bad_sum() -> {Zlib.inflate([120, 1, 75, 76, 74, 78, 132, 33, 0, 29, 224, 4, 152]) == None{} : Bytes()}:
  {==}

def cut() -> {Zlib.inflate([120, 1, 1, 0, 0, 255, 255, 0, 0, 0]) == None{} : Bytes()}:
  {==}

def nothing() -> {Zlib.inflate([]) == None{} : Bytes()}:
  {==}
