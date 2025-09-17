export type Sector = { id: number; name: string; price_eur: number; initial_quota: number; sold_count: number; hold_count: number; };
export type OrderStatus = 'DRAFT'|'HOLD'|'SENT'|'CANCELLED';
export type CustomerType = 'PRIVATE'|'LEGAL';
