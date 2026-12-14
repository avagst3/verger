use std::io::Cursor;

use verger_back::{
    auth::{
        derive_username_base,
        jwt::{
            decode_access_token, encode_access_token, generate_refresh_token, hash_refresh_token,
        },
        password::{hash_password, verify_password},
        validate_email, validate_password, validate_username,
    },
    routes::images::{detect_image_type, extension_for_mime},
};
use uuid::Uuid;

#[test]
fn password_hash_and_verify_roundtrip() {
    let hash = hash_password("motdepasse-securise").expect("hash");
    assert!(verify_password("motdepasse-securise", &hash).expect("verify"));
    assert!(!verify_password("wrong-password", &hash).expect("verify"));
}

#[test]
fn jwt_encode_decode_roundtrip() {
    let user_id = Uuid::new_v4();
    let secret = "super-secret-jwt-key-with-plenty-of-entropy";
    let token = encode_access_token(user_id, secret, 3600).expect("encode");
    let decoded = decode_access_token(&token, secret).expect("decode");
    assert_eq!(decoded, user_id);
    assert!(decode_access_token(&token, "different-secret").is_err());
}

#[test]
fn refresh_tokens_are_unique_and_hashed() {
    let a = generate_refresh_token();
    let b = generate_refresh_token();
    assert_ne!(a, b);
    assert_eq!(hash_refresh_token(&a).len(), 64);
    assert_ne!(hash_refresh_token(&a), a);
}

#[test]
fn validators_match_flutter_rules() {
    assert_eq!(validate_email("  Alice@Mail.Com ").unwrap(), "alice@mail.com");
    assert!(validate_email("bad-email").is_err());

    assert_eq!(validate_username("alice_01").unwrap(), "alice_01");
    assert!(validate_username("ab").is_err());
    assert!(validate_username("bad name!").is_err());

    assert!(validate_password("12345678").is_ok());
    assert!(validate_password("short").is_err());
}

#[test]
fn derive_username_from_google_identity() {
    let u = derive_username_base(Some("Jean Dupont"), "jean@gmail.com");
    assert_eq!(u, "Jean.Dupont");
    assert!(validate_username(&u).is_ok());

    let short = derive_username_base(Some("Al"), "al@gmail.com");
    assert!(short.len() >= 3);
    assert!(validate_username(&short).is_ok());
}

#[test]
fn image_magic_bytes_detection() {
    let png = [0x89, b'P', b'N', b'G', 0x0D, 0x0A, 0x1A, 0x0A, 0x00];
    assert_eq!(detect_image_type(&png), Some(("image/png", "png")));

    let jpg = [0xFF, 0xD8, 0xFF, 0xE0];
    assert_eq!(detect_image_type(&jpg), Some(("image/jpeg", "jpg")));

    let webp = b"RIFF\x00\x00\x00\x00WEBP";
    assert_eq!(detect_image_type(webp), Some(("image/webp", "webp")));

    let bad = b"<html>not an image</html>";
    assert_eq!(detect_image_type(bad), None);
    assert_eq!(extension_for_mime("image/jpeg"), "jpg");

    // Verify Cursor compiles cleanly with zip usage in crate
    let _ = Cursor::new(Vec::<u8>::new());
}
