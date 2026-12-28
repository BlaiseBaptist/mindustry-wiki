//! Just enough JSON to read designs.
#[derive(Clone, Debug, PartialEq)]
pub enum Json {
    Null,
    Bool(bool),
    Num(f64),
    Str(String),
    Arr(Vec<Json>),
    Obj(Vec<(String, Json)>),
}

impl Json {
    pub fn parse(text: &str) -> Result<Json, String> {
        let mut p = Parser { s: text.as_bytes(), i: 0 };
        let v = p.value()?;
        p.space();
        if p.i < p.s.len() {
            return Err(p.err("more text"));
        }
        Ok(v)
    }
    pub fn get(&self, key: &str) -> Option<&Json> {
        match self {
            Json::Obj(o) => o.iter().find(|(k, _)| k == key).map(|(_, v)| v).filter(|v| **v != Json::Null),
            _ => None,
        }
    }
    pub fn num(&self) -> Option<f64> {
        if let Json::Num(n) = self { Some(*n) } else { None }
    }
    pub fn str(&self) -> Option<&str> {
        if let Json::Str(s) = self { Some(s) } else { None }
    }
    pub fn arr(&self) -> Option<&[Json]> {
        if let Json::Arr(a) = self { Some(a) } else { None }
    }
    /// `[x, y]`
    pub fn point(&self) -> Option<(i32, i32)> {
        match self.arr()? {
            [x, y] => Some((x.num()? as i32, y.num()? as i32)),
            _ => None,
        }
    }
}

struct Parser<'a> {
    s: &'a [u8],
    i: usize,
}
impl Parser<'_> {
    fn err(&self, what: &str) -> String {
        format!("JSON: unexpected {what} at byte {}", self.i)
    }
    fn space(&mut self) {
        while self.s.get(self.i).is_some_and(|c| c.is_ascii_whitespace()) {
            self.i += 1;
        }
    }
    fn eat(&mut self, c: u8) -> bool {
        self.space();
        let hit = self.s.get(self.i) == Some(&c);
        self.i += hit as usize;
        hit
    }
    fn value(&mut self) -> Result<Json, String> {
        self.space();
        match self.s.get(self.i) {
            Some(b'{') => {
                self.i += 1;
                let mut out = vec![];
                if self.eat(b'}') {
                    return Ok(Json::Obj(out));
                }
                loop {
                    self.space();
                    let k = self.string()?;
                    if !self.eat(b':') {
                        return Err(self.err("key"));
                    }
                    out.push((k, self.value()?));
                    if self.eat(b'}') {
                        return Ok(Json::Obj(out));
                    }
                    if !self.eat(b',') {
                        return Err(self.err("text in object"));
                    }
                }
            }
            Some(b'[') => {
                self.i += 1;
                let mut out = vec![];
                if self.eat(b']') {
                    return Ok(Json::Arr(out));
                }
                loop {
                    out.push(self.value()?);
                    if self.eat(b']') {
                        return Ok(Json::Arr(out));
                    }
                    if !self.eat(b',') {
                        return Err(self.err("text in array"));
                    }
                }
            }
            Some(b'"') => Ok(Json::Str(self.string()?)),
            _ => {
                let start = self.i;
                while self.s.get(self.i).is_some_and(|c| c.is_ascii_alphanumeric() || b"+-.".contains(c)) {
                    self.i += 1;
                }
                match std::str::from_utf8(&self.s[start..self.i]).unwrap() {
                    "null" => Ok(Json::Null),
                    "true" => Ok(Json::Bool(true)),
                    "false" => Ok(Json::Bool(false)),
                    n => n.parse().map(Json::Num).map_err(|_| self.err("text")),
                }
            }
        }
    }
    fn string(&mut self) -> Result<String, String> {
        if self.s.get(self.i) != Some(&b'"') {
            return Err(self.err("text, not a string,"));
        }
        self.i += 1;
        let mut out = vec![];
        loop {
            match self.s.get(self.i) {
                None => return Err(self.err("end")),
                Some(b'"') => {
                    self.i += 1;
                    return String::from_utf8(out).map_err(|e| e.to_string());
                }
                Some(b'\\') => {
                    self.i += 1;
                    match self.s.get(self.i) {
                        Some(b'n') => out.push(b'\n'),
                        Some(b't') => out.push(b'\t'),
                        Some(b'u') => {
                            let hex = self.s.get(self.i + 1..self.i + 5).ok_or("JSON: short escape")?;
                            let code = u32::from_str_radix(std::str::from_utf8(hex).unwrap_or(""), 16).map_err(|e| e.to_string())?;
                            out.extend(char::from_u32(code).unwrap_or('?').to_string().bytes());
                            self.i += 4;
                        }
                        Some(&c) => out.push(c),
                        None => return Err(self.err("end")),
                    }
                    self.i += 1;
                }
                Some(&c) => {
                    out.push(c);
                    self.i += 1;
                }
            }
        }
    }
}
