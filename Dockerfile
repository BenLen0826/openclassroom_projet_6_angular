# =========================================================
# Étape 1 : "build" - compile l'application Angular avec Node
# =========================================================
FROM node:22-alpine AS build

WORKDIR /app

# On copie d'abord uniquement les manifestes de dépendances :
# tant qu'ils ne changent pas, Docker réutilise le cache de "npm ci".
COPY package.json package-lock.json ./
RUN npm ci

# Puis le reste du code source, et on lance le build de production
COPY . .
RUN npm run build

# =========================================================
# Étape 2 : "runtime" - sert les fichiers statiques avec Nginx
# =========================================================
FROM nginx:1.27-alpine

# Configuration Nginx fournie par le projet (racine du site = /app)
COPY nginx/nginx.conf /etc/nginx/nginx.conf

# On ne récupère QUE le résultat du build (pas Node, pas node_modules)
COPY --from=build /app/dist/olympic-games-starter/browser /app

EXPOSE 80

CMD ["nginx", "-g", "daemon off;"]
