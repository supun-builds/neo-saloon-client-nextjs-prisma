# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

@AGENTS.md

## Commands

```bash
npm run dev                          # dev server on :3000
npm run build
npx tsc --noEmit                     # type-check
npx prisma generate                  # regenerate client into app/generated/prisma
npx prisma migrate dev --name <name> # create and apply a migration
npx prisma db seed                   # runs prisma/seed.ts
```

No linter or test framework is configured; type-checking is the only automated check.

- `app/generated/prisma` is gitignored and there is no postinstall hook. Run `prisma generate` after a fresh install and after every schema change (Prisma 7's `migrate dev` does not do it).
- Prisma config is in `prisma7.config.ts`, which the CLI picks up automatically. The datasource URL is set there, not in `schema.prisma`.
- The seed uses plain `create`, so it fails if the admin user already exists.

Environment variables: `DATABASE_URL`, `JOSE_SECRET`, `NEXT_PUBLIC_SUPABASE_URL`, `SUPABASE_SECRET_KEY`, and optional `PREFERED_STORAGE_PROVIDER` (spelled this way in code; only `supabase` is implemented).

## Architecture

Despite the name, this is currently a backend: a JSON API in `app/api/*/route.ts` over Postgres. `app/page.tsx` is still the starter page. The API is called cross-origin with cookies from a frontend on `http://localhost:3001`; `proxy.ts` (Next 16's replacement for middleware) handles CORS for `/api/*`, and new origins go in its `allowedOrigins`.

### Request flow

Route handler: check privilege, validate the body with a Zod schema from `types/dto/`, call a function in `controllers/<domain>/`, map the result to `NextResponse.json({ message, ... })`.

Services and orders follow this. Products and users are older and keep validation and Prisma queries inline in the route. The shared helpers are in `utils/`: `getUser`/`isPrivileged`, `getFirstError` (first Zod message), and `getPaginationInfo` (`pageNumber`/`pageSize` query params).

Resource ids are passed as query params, not dynamic segments: `id` for products, users and media, `serviceId` for services.

### Auth

`POST /api/auth` signs a JWT and sets it as the httpOnly `login-token` cookie. Its payload is `RequestUser`, including `privileges`, so privilege changes only take effect at the next login.

Authorization uses `User.privileges` strings, not `role`: an `ADMIN` with no privileges (such as the seeded one) can do nothing privileged. `"*"` grants everything. Prefixes are inconsistent, so copy the exact string from the route: `products:*` vs `product:read` (byId), `users:read` vs `user:edit`, `service:*`.

### Data

- Import the client from `@/lib/prisma`, enums from `@/app/generated/prisma/enums`, and `Prisma` from `@/app/generated/prisma/client`, never from `@prisma/client`.
- Products and services are soft-deleted with `status: DELETED`; reads must filter it out.
- Money is `Decimal`, except `Product.price`/`compareAt`, which are `Float`.
- `createOrder` runs in a serializable transaction, takes prices from the database rather than the client, and decrements stock with a conditional `updateMany` to prevent overselling. Guest orders are allowed.
- Existing misspellings are part of the schema and file names (`Appoinment`, `productUpdateReuest.ts`, `pageInfoRetieval.ts`); match them.
- The schema has models with no API yet: appointments, payments, carts, leaves, holidays, OTPs.

### Media

Files are uploaded first through `POST /api/media` (images and PDFs, up to 50MB), which stores the object in the Supabase `media` bucket and returns a `Media` row. Other resources then reference it by id. `Media.url` is the bucket object name, not a URL; `GET /api/media?id=` redirects to a signed URL.

Products relate to `Media` directly. Services and variants go through the ordered join tables `ServiceMediaRecord` and `VariantMediaRecord`, so set `mediaId` and `index` on a join row instead of connecting `Media` ids.
