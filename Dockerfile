# --- Étape 1: Construction (Build Stage) ---
# Utilise une image Node.js avec les outils de développement nécessaires
FROM node:20-alpine AS build

# Définit le répertoire de travail dans le conteneur
WORKDIR /app

# Copie package.json et package-lock.json pour installer les dépendances en premier
COPY package*.json ./

# Installe les dépendances (y compris devDependencies)
RUN npm install

# Copie le reste du code source
COPY . .

# Compile le code TypeScript en JavaScript dans le dossier 'dist'
RUN npm run build


# --- Étape 2: Production (Production Stage) ---
# Utilise une image Node.js plus légère pour l'environnement de production
FROM node:20-alpine AS production

WORKDIR /app

# Copie uniquement les fichiers package*.json pour installer les dépendances de PROD
COPY package*.json ./

# Installe seulement les dépendances de production (--only=production)
RUN npm install --only=production

# Copie le code compilé (le dossier 'dist') depuis l'étape de construction
COPY --from=build /app/dist ./dist

# Expose le port sur lequel l'application s'exécute
EXPOSE 3000

# Commande pour démarrer l'application lorsque le conteneur démarre
CMD ["npm", "start"]
