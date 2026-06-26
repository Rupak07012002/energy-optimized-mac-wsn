# GITHUB_UPLOAD_GUIDE.md
# How to Upload This Project to GitHub — Step by Step

---

## Prerequisites

Make sure you have:
- A [GitHub account](https://github.com) (free)
- Git installed on your computer

### Install Git

**Ubuntu/Debian:**
```bash
sudo apt-get install git
```

**Windows:** Download from https://git-scm.com/download/win

**macOS:**
```bash
brew install git
```

Verify:
```bash
git --version
# git version 2.x.x
```

---

## Step 1: Configure Git (First Time Only)

```bash
git config --global user.name  "Your Name"
git config --global user.email "your-email@example.com"
```

---

## Step 2: Create a New Repository on GitHub

1. Go to [https://github.com](https://github.com) and log in.
2. Click the **"+"** icon (top-right) → **"New repository"**.
3. Fill in:
   - **Repository name:** `P112-Energy-Optimized-MAC-WSN`
   - **Description:** `Final Year Project – Energy Optimized MAC Scheme for Cluster-based WSN`
   - **Visibility:** Public *(or Private if preferred)*
   - ❌ Do NOT check "Add a README file" (we already have one)
4. Click **"Create repository"**.

GitHub will show you a page with setup commands — keep it open.

---

## Step 3: Initialize Git in the Project Folder

On your computer, open a terminal and navigate to the project folder:

```bash
cd path/to/P112-Energy-Optimized-MAC-WSN
```

Initialize the Git repository:

```bash
git init
```

---

## Step 4: Add All Files

```bash
git add .
```

Check what will be committed:

```bash
git status
```

---

## Step 5: Make the First Commit

```bash
git commit -m "Initial commit: P112 Final Year Project – Energy Optimized MAC for WSN"
```

---

## Step 6: Connect to GitHub

Copy the remote URL from the GitHub page you kept open (it looks like
`https://github.com/your-username/P112-Energy-Optimized-MAC-WSN.git`), then run:

```bash
git remote add origin https://github.com/YOUR-USERNAME/P112-Energy-Optimized-MAC-WSN.git
```

Set the branch to `main`:

```bash
git branch -M main
```

---

## Step 7: Push to GitHub

```bash
git push -u origin main
```

You will be prompted for:
- **Username:** your GitHub username
- **Password:** your GitHub Personal Access Token (PAT)

> ⚠️ GitHub no longer accepts passwords for Git pushes since August 2021.
> You need a **Personal Access Token (PAT)** instead.

### Create a Personal Access Token (PAT)

1. Go to **GitHub → Settings → Developer settings → Personal access tokens → Tokens (classic)**
2. Click **"Generate new token (classic)"**
3. Set note: `git-push`
4. Set expiration: 90 days
5. Check scope: ✅ `repo` (full control)
6. Click **"Generate token"**
7. **Copy the token immediately** — you won't see it again!

Use this token as your password when Git asks for it.

---

## Step 8: Verify the Upload

1. Go to `https://github.com/YOUR-USERNAME/P112-Energy-Optimized-MAC-WSN`
2. You should see the full project with:
   - `README.md` rendered beautifully
   - `docs/` folder with all project documents
   - `simulation/` folder with TCL and C++ files
   - `scripts/` folder with analysis tools
   - `results/` folder with generated graphs
   - `papers/` folder with reference PDFs

---

## Full Command Sequence (copy-paste)

```bash
# Navigate to project
cd path/to/P112-Energy-Optimized-MAC-WSN

# Initialize and commit
git init
git add .
git commit -m "Initial commit: P112 Final Year Project – Energy Optimized MAC for WSN"

# Connect to GitHub (replace YOUR-USERNAME)
git remote add origin https://github.com/YOUR-USERNAME/P112-Energy-Optimized-MAC-WSN.git
git branch -M main
git push -u origin main
```

---

## Future Updates

After making changes, use:

```bash
git add .
git commit -m "Description of what changed"
git push
```

---

## Tips

- Use **private repository** if you don't want your project publicly visible before submission.
- You can change visibility anytime: Repository → Settings → Danger Zone → Change visibility.
- Add your guide/supervisor as a collaborator: Repository → Settings → Collaborators → Add people.
