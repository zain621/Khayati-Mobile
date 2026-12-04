# Mobile testing guide

Production API: `https://api.khayati.ae/api/v1/`  
Socket: `https://api.khayati.ae`

## 1. Access accounts (status check)

OTP is always **`000000`** (no SMS). Country **+971**.

| Role | National | E.164 | Use for |
|------|----------|-------|---------|
| Customer | `0000971` | `9710000971` | Customer home, orders, catalog browse |
| Independent tailor | `0000972` | `9710000972` | Tailor home / request status |
| Shop owner | `0000973` | `9710000973` | Shop home / catalog status |

Login: open app → phone → OTP `000000` → land on role home.

Password if prompted: `Access@123`.

The old comprehensive demo (`0000974`) and dummy login panel copy are removed.

## 2. Smoke checks

1. Logout if needed → login with access phone → OTP `000000`.
2. Confirm role home loads without errors.
3. Customer: open catalog / one product.
4. Independent: open home / requests area.
5. Shop owner: open shop / products area.

## 3. Backend seed (VPS)

```bash
cd /opt/khayati
docker compose exec backend node prisma/seed.cjs
```

Or from this repo (admin API cleanup + recreate):

```powershell
cd E:\Khayati\Khayati-backend
powershell -ExecutionPolicy Bypass -File prisma\replace-access-accounts.ps1
```
