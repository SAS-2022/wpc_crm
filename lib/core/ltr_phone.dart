/// A phone number for display, always reading left to right (2026-12-24):
/// in the Arabic layout "+966 50 …" otherwise shows as "966 50 …+".
/// Only for text on screen — never save, dial or compare the result.
String ltrPhone(String phone) => phone.isEmpty ? '' : '\u200E$phone\u200E';
