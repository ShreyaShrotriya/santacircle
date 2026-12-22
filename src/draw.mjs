import { randomInt } from 'node:crypto';

// Server-only domain function. Persistence and authorization belong to the service layer.
export function draw(participantIds) {
  if (!Array.isArray(participantIds) || participantIds.length < 3 || participantIds.length > 100 || participantIds.some(id => typeof id !== 'string' || !id.trim()) || new Set(participantIds).size !== participantIds.length) throw new Error('Expected 3–100 distinct participant IDs');
  const ids = [...participantIds];
  let recipients;
  do {
    recipients = [...ids];
    for (let i = recipients.length - 1; i > 0; i--) {
      const j = randomInt(i + 1);
      [recipients[i], recipients[j]] = [recipients[j], recipients[i]];
    }
  } while (recipients.some((id, i) => id === ids[i]));
  return ids.map((giverId, i) => ({ giverId, recipientId: recipients[i] }));
}
export function invitationCode() {
  const alphabet = 'ABCDEFGHJKMNPQRSTUVWXYZ23456789';
  return Array.from({length: 8}, () => alphabet[randomInt(alphabet.length)]).join('');
}
