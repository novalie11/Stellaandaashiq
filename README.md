# Stella & Aashiq — Sri Lanka 2026

A shared photo and video gallery with a guestbook, for the trip and the wedding. Guests open the link, add photos and videos, download them, and write messages. No accounts needed.

It runs on **GitHub Pages** (the website) and **Supabase** (free storage and database).

## Files

- `index.html`: the page
- `config.js`: your Supabase address and public key (fill in once)
- `supabase-setup.sql`: creates the storage and tables (run once)
- `sea.mp4`, `sea.jpg`: the looping header video and its still frame

## Setup (about 10 minutes)

1. **Create a Supabase project.** Go to supabase.com, sign up (free), and create a new project. Any name and region is fine.
2. **Turn on anonymous sign-ins.** In the dashboard: Authentication → Sign In / Providers → enable *Allow anonymous sign-ins* → Save. This lets guests upload without making an account.
3. **Run the setup.** SQL Editor → New query → paste everything from `supabase-setup.sql` → Run.
4. **Connect the page.** Copy the *Project URL* and the *anon* (or *publishable*) key from Project Settings → API, paste them into `config.js`, and commit.
5. **Turn on GitHub Pages.** In this repository: Settings → Pages → Source: *Deploy from a branch* → Branch `main`, folder `/ (root)` → Save. After a minute the site is live at `https://novalie11.github.io/Stellaandaashiq/`.

## Good to know

- **Limits on the free plan:** 1 GB of storage in total, 50 MB per file. The bar at the bottom of the page shows how much is used.
- **Free projects pause after a week with no visits.** If the gallery stops loading, open the Supabase dashboard and press *Restore*. Nothing is lost.
- **Deleting:** guests can delete what they added from the same phone or computer. To remove anything else, delete the row in Table Editor (`media` or `guestbook`) and the file in Storage → `gallery`.
- **Anyone with the link can add.** Only share the link with guests.
