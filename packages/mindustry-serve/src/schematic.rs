//! Just enough of Mindustry's schematic format (mindustry.game.Schematics) to validate an upload
//! and rewrite its tags: base64 of `msch`, a version byte, then a zlib stream of
//! `width:i16 height:i16 tags:(u8 count, modified-UTF pairs) blocks:(u8 count, names) tiles:i32 ...`.

use base64::alphabet::STANDARD;
use base64::engine::{DecodePaddingMode, GeneralPurpose, GeneralPurposeConfig};
use base64::Engine as _;
use flate2::{Compression, Decompress, FlushDecompress, Status};
use std::io::Write;

const MAX_TILES: i32 = 100_000;
const MAX_INFLATED: usize = 8 << 20;

const B64: GeneralPurpose = GeneralPurpose::new(
    &STANDARD,
    GeneralPurposeConfig::new().with_decode_allow_trailing_bits(true).with_decode_padding_mode(DecodePaddingMode::RequireCanonical),
);

pub struct Info {
    pub name: String,
    pub w: i16,
    pub h: i16,
    pub n: i32,
}

/// Decode the schematic's container: the raw bytes and the inflated payload.
fn open(s: &str) -> Result<(Vec<u8>, Vec<u8>), String> {
    let raw = B64.decode(s).map_err(|e| e.to_string())?;
    if raw.len() < 4 || &raw[..4] != b"msch" {
        return Err("not a schematic".into());
    }
    let input = raw.get(5..).unwrap_or(&[]);
    // Like zlib.decompressobj().decompress(data, limit): a truncated stream or trailing bytes are
    // fine, more than the limit is not.
    let mut d = Decompress::new(true);
    let mut out = Vec::with_capacity(input.len() * 4);
    loop {
        if out.len() == out.capacity() {
            out.reserve((out.capacity()).max(4096));
        }
        let (before_in, before_out) = (d.total_in(), d.total_out());
        let status = d.decompress_vec(&input[d.total_in() as usize..], &mut out, FlushDecompress::None).map_err(|e| e.to_string())?;
        if out.len() > MAX_INFLATED {
            return Err("too large".into());
        }
        if status == Status::StreamEnd || (d.total_in() == before_in && d.total_out() == before_out) {
            break;
        }
    }
    Ok((raw, out))
}

struct Reader<'a> {
    data: &'a [u8],
    p: usize,
}

impl<'a> Reader<'a> {
    fn take(&mut self, n: usize) -> Result<&'a [u8], String> {
        if self.p + n > self.data.len() {
            return Err("truncated".into());
        }
        self.p += n;
        Ok(&self.data[self.p - n..self.p])
    }

    fn u8(&mut self) -> Result<u8, String> {
        Ok(self.take(1)?[0])
    }

    fn utf(&mut self) -> Result<String, String> {
        let n = u16::from_be_bytes(self.take(2)?.try_into().unwrap()) as usize;
        decode_modified_utf8(self.take(n)?)
    }
}

/// DataInput.readUTF: modified UTF-8 (NUL as C0 80, surrogates encoded one by one). Unpaired
/// surrogates become U+FFFD.
fn decode_modified_utf8(b: &[u8]) -> Result<String, String> {
    let bad = || "invalid utf-8 in a tag".to_string();
    let mut units: Vec<u16> = Vec::with_capacity(b.len());
    let mut i = 0;
    while i < b.len() {
        let c = b[i];
        let cont = |k: usize| b.get(i + k).filter(|&&x| x & 0xc0 == 0x80).map(|&x| (x & 0x3f) as u32).ok_or_else(bad);
        if c < 0x80 {
            units.push(c as u16);
            i += 1;
        } else if c == 0xc0 && b.get(i + 1) == Some(&0x80) {
            units.push(0);
            i += 2;
        } else if (0xc2..0xe0).contains(&c) {
            units.push((((c as u32 & 0x1f) << 6) | cont(1)?) as u16);
            i += 2;
        } else if (0xe0..0xf0).contains(&c) {
            let v = ((c as u32 & 0x0f) << 12) | (cont(1)? << 6) | cont(2)?;
            if v < 0x800 {
                return Err(bad());
            }
            units.push(v as u16);
            i += 3;
        } else if (0xf0..0xf5).contains(&c) {
            let v = ((c as u32 & 0x07) << 18) | (cont(1)? << 12) | (cont(2)? << 6) | cont(3)?;
            if !(0x10000..=0x10ffff).contains(&v) {
                return Err(bad());
            }
            let v = v - 0x10000;
            units.push(0xd800 | (v >> 10) as u16);
            units.push(0xdc00 | (v & 0x3ff) as u16);
            i += 4;
        } else {
            return Err(bad());
        }
    }
    Ok(String::from_utf16_lossy(&units))
}

/// DataOutput.writeUTF: a u16 length, then modified UTF-8 of each UTF-16 unit.
fn modified_utf(text: &str) -> Result<Vec<u8>, String> {
    let mut data = Vec::new();
    for u in text.encode_utf16() {
        match u {
            0 => data.extend_from_slice(&[0xc0, 0x80]),
            1..=0x7f => data.push(u as u8),
            0x80..=0x7ff => data.extend_from_slice(&[0xc0 | (u >> 6) as u8, 0x80 | (u & 0x3f) as u8]),
            _ => data.extend_from_slice(&[0xe0 | (u >> 12) as u8, 0x80 | ((u >> 6) & 0x3f) as u8, 0x80 | (u & 0x3f) as u8]),
        }
    }
    let n = u16::try_from(data.len()).map_err(|_| "tag too long".to_string())?;
    let mut out = n.to_be_bytes().to_vec();
    out.extend(data);
    Ok(out)
}

/// Validate a schematic string and read its name and size.
pub fn info(s: &str) -> Result<Info, String> {
    let (_, data) = open(s)?;
    let mut r = Reader { data: &data, p: 0 };
    let w = i16::from_be_bytes(r.take(2)?.try_into().unwrap());
    let h = i16::from_be_bytes(r.take(2)?.try_into().unwrap());
    let mut name = None;
    for _ in 0..r.u8()? {
        let k = r.utf()?;
        let v = r.utf()?;
        if k == "name" {
            name = Some(v);
        }
    }
    for _ in 0..r.u8()? {
        r.utf()?;
    }
    let n = i32::from_be_bytes(r.take(4)?.try_into().unwrap());
    if !((1..=4096).contains(&w) && (1..=4096).contains(&h) && (0..=MAX_TILES).contains(&n)) {
        return Err("bad size".into());
    }
    let name = name.filter(|s| !s.is_empty()).unwrap_or_else(|| "unnamed".into());
    Ok(Info { name: name.chars().take(200).collect(), w, h, n })
}

/// The same schematic with these tags set (in this order, after the ones it keeps); the version,
/// unknown tags and all block/config bytes are preserved verbatim.
pub fn with_tags(s: &str, edits: &[(String, String)]) -> Result<String, String> {
    let (raw, data) = open(s)?;
    let mut r = Reader { data: &data, p: 0 };
    r.take(4)?;
    let mut keep: Vec<Vec<u8>> = Vec::new();
    for _ in 0..r.u8()? {
        let start = r.p;
        let k = r.utf()?;
        r.utf()?;
        if !edits.iter().any(|(e, _)| *e == k) {
            keep.push(data[start..r.p].to_vec());
        }
    }
    for (k, v) in edits {
        let mut pair = modified_utf(k)?;
        pair.extend(modified_utf(v)?);
        keep.push(pair);
    }
    let count = u8::try_from(keep.len()).map_err(|_| "too many tags".to_string())?;
    let mut payload = data[..4].to_vec();
    payload.push(count);
    payload.extend(keep.concat());
    payload.extend_from_slice(&data[r.p..]);
    let mut z = flate2::write::ZlibEncoder::new(raw[..5].to_vec(), Compression::default());
    z.write_all(&payload).map_err(|e| e.to_string())?;
    Ok(B64.encode(z.finish().map_err(|e| e.to_string())?))
}

/// A list of strings as Python's `json.dumps(list, ensure_ascii=False)` writes it (the format
/// the library has always stored in the `labels` tag).
pub fn python_json_list(items: &[String]) -> String {
    let quote = |s: &str| {
        let mut out = String::from("\"");
        for c in s.chars() {
            match c {
                '"' => out.push_str("\\\""),
                '\\' => out.push_str("\\\\"),
                '\n' => out.push_str("\\n"),
                '\r' => out.push_str("\\r"),
                '\t' => out.push_str("\\t"),
                '\u{8}' => out.push_str("\\b"),
                '\u{c}' => out.push_str("\\f"),
                c if (c as u32) < 0x20 => out.push_str(&format!("\\u{:04x}", c as u32)),
                c => out.push(c),
            }
        }
        out.push('"');
        out
    };
    format!("[{}]", items.iter().map(|s| quote(s)).collect::<Vec<_>>().join(", "))
}

#[cfg(test)]
mod tests {
    use super::*;

    fn schematic(tags: &[(&str, &str)], w: i16, n: i32) -> String {
        let mut inner = Vec::new();
        inner.extend(w.to_be_bytes());
        inner.extend(2i16.to_be_bytes());
        inner.push(tags.len() as u8);
        for (k, v) in tags {
            inner.extend(modified_utf(k).unwrap());
            inner.extend(modified_utf(v).unwrap());
        }
        inner.push(1);
        inner.extend(modified_utf("conveyor").unwrap());
        inner.extend(n.to_be_bytes());
        inner.extend(b"tile bytes");
        let mut z = flate2::write::ZlibEncoder::new(b"msch\x01".to_vec(), Compression::default());
        z.write_all(&inner).unwrap();
        B64.encode(z.finish().unwrap())
    }

    #[test]
    fn reads_name_and_size() {
        let i = info(&schematic(&[("name", "Hi 🚀\0")], 3, 5)).unwrap();
        assert_eq!((i.name.as_str(), i.w, i.h, i.n), ("Hi 🚀\0", 3, 2, 5));
        assert_eq!(info(&schematic(&[], 3, 0)).unwrap().name, "unnamed");
        assert!(info(&schematic(&[], 0, 0)).is_err());
        assert!(info(&schematic(&[], 3, MAX_TILES + 1)).is_err());
        assert!(info("bXNjaA").is_err(), "unpadded");
        assert!(info("not base64!").is_err());
        assert!(info(&B64.encode(b"mschXjunk")).is_err());
    }

    #[test]
    fn rewrites_tags_keeping_the_rest() {
        let s = schematic(&[("name", "old"), ("keep", "me"), ("description", "d")], 3, 1);
        let edits = vec![("name".to_string(), "new 🚀".to_string()), ("description".to_string(), "two\nlines".to_string())];
        let out = with_tags(&s, &edits).unwrap();
        let (raw, data) = open(&out).unwrap();
        assert_eq!(&raw[..5], b"msch\x01");
        let mut r = Reader { data: &data, p: 4 };
        assert_eq!(r.u8().unwrap(), 3);
        let pairs: Vec<(String, String)> = (0..3).map(|_| (r.utf().unwrap(), r.utf().unwrap())).collect();
        assert_eq!(pairs[0], ("keep".into(), "me".into()));
        assert_eq!(pairs[1], ("name".into(), "new 🚀".into()));
        assert_eq!(pairs[2], ("description".into(), "two\nlines".into()));
        assert!(data.ends_with(b"tile bytes"));
        assert_eq!(info(&out).unwrap().name, "new 🚀");
    }

    #[test]
    fn modified_utf8_round_trip() {
        for s in ["", "abc", "\0", "é", "€", "🚀", "a\0🚀b"] {
            let enc = modified_utf(s).unwrap();
            assert!(!enc[2..].contains(&0));
            assert_eq!(decode_modified_utf8(&enc[2..]).unwrap(), s);
        }
        assert_eq!(modified_utf("🚀").unwrap(), vec![0, 6, 0xed, 0xa0, 0xbd, 0xed, 0xba, 0x80]);
        assert!(decode_modified_utf8(&[0xff]).is_err());
    }

    #[test]
    fn labels_json_matches_python() {
        let tags = ["power", "a,b", "🚀", "<test>", "q\"\\\n\u{1}"].map(String::from);
        assert_eq!(python_json_list(&tags), "[\"power\", \"a,b\", \"🚀\", \"<test>\", \"q\\\"\\\\\\n\\u0001\"]");
        assert_eq!(python_json_list(&[]), "[]");
    }
}
