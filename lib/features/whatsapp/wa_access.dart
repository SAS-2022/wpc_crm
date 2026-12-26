import '../../core/app_user.dart';

/// Who uses WhatsApp in WPC (2026-12-24, user): the developer account and GMs
/// every number; a sales executive their own number; a KAM their own and the
/// numbers of the people under them (`users.kamId`) — those to read only, the
/// person who uses the number is the one who answers. Same rules as
/// functions/waAccess.js and `waSees` in firestore.rules.

/// Everything: all chats, connecting numbers, templates, news, deleting.
bool managesWhatsapp(AppUser? u) => seesOdoo(u);

/// May open the WhatsApp page.
bool seesWhatsapp(AppUser? u) =>
    managesWhatsapp(u) || (u != null && u.active && (u.hasRole(UserRole.salesExec) || u.hasRole(UserRole.kam)));

/// May write from a number (or in a chat on it) used by [ownerId].
bool writesFromWa(AppUser? u, String? ownerId) =>
    managesWhatsapp(u) || (seesWhatsapp(u) && ownerId != null && ownerId == u!.id);

/// Opening a chat marks it read only for the person who uses the number (or
/// when nobody does): a manager looking in must not clear their badges.
bool readsOnOpen(AppUser? u, String? ownerId) => u != null && (ownerId == u.id || (ownerId == null && managesWhatsapp(u)));
