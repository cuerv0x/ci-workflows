// ABOUTME: Fixture library with one function and one test.
// ABOUTME: Exists only so the shared Rust workflow has something to format, lint and test.

pub fn double(value: i32) -> i32 {
    value * 2
}

#[cfg(test)]
mod tests {
    use super::double;

    #[test]
    fn doubles_a_number() {
        assert_eq!(double(21), 42);
    }
}
