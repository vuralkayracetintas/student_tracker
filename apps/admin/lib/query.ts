type Value = string | string[] | undefined;
const one = (value: Value) => (Array.isArray(value) ? value[0] : value) ?? '';

export const pageOf = (value: Value) => {
  const page = Number(one(value));
  return Number.isInteger(page) && page >= 1 && page <= 10_000 ? page : 1;
};
export const statuses = ['all', 'active', 'suspended', 'plus'] as const;
export const statusOf = (value: Value) => statuses.find((status) => status === one(value)) ?? 'all';
export const searchOf = (value: Value) => one(value).trim().slice(0, 254);
