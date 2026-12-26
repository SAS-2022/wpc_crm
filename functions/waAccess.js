// Who sees which WhatsApp chats (2026-12-24, user: "Sales executive can see
// their own whatsapp number, KAM can see their own and the people under them").
//
// A number belongs to one person (wa_numbers.ownerId). The number and every
// chat on it carry
//   ownerId   = that person (the only one of the sales team who writes there)
//   viewerIds = the owner + their KAM (users.kamId, while an active KAM)
// so the app can list them (`viewerIds` array-contains) and the rules check
// them. The developer account and GMs ("managers" here) see and use all.
// Same rules as `waSees` in firestore.rules and wa_access.dart in the app.

const rolesOf = (u) => [u?.role, ...(u?.extraRoles || [])].filter(Boolean);

/** Sales executives and KAMs (main or extra role) use WhatsApp in WPC. */
const isWaSales = (u) => !!u && u.active === true && rolesOf(u).some((r) => r === 'sales_exec' || r === 'kam');

/** {ownerId, viewerIds} of a number; [users] = {uid: data}. */
function waAccess(ownerId, users) {
  if (!ownerId) return { ownerId: null, viewerIds: [] };
  const viewers = new Set([ownerId]);
  const kamId = users[ownerId]?.kamId;
  const kam = kamId ? users[kamId] : null;
  if (kam && kam.active === true && rolesOf(kam).includes('kam')) viewers.add(kamId);
  return { ownerId, viewerIds: [...viewers].sort() };
}

/** What a chat takes over from its number's doc. */
const chatAccess = (number) => ({ ownerId: number?.ownerId || null, viewerIds: number?.viewerIds || [] });

const sameAccess = (doc, want) => (doc?.ownerId || null) === want.ownerId
  && Array.isArray(doc?.viewerIds) && doc.viewerIds.length === want.viewerIds.length
  && doc.viewerIds.every((v, i) => v === want.viewerIds[i]);

/** Did a users write change who sees WhatsApp chats? ([b] / [a] = data or null) */
const userAffectsWa = (b, a) => ['kamId', 'active', 'role', 'extraRoles']
  .some((k) => JSON.stringify(b?.[k] ?? null) !== JSON.stringify(a?.[k] ?? null));

/** [who] = {uid, manager, sales}; [number] = the wa_numbers data. */
const mayRead = (who, number) => who.manager || (who.sales && (number?.viewerIds || []).includes(who.uid));
const mayWrite = (who, number) => who.manager || (who.sales && !!number?.ownerId && number.ownerId === who.uid);

module.exports = { isWaSales, waAccess, chatAccess, sameAccess, userAffectsWa, mayRead, mayWrite };
