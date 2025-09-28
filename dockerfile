# Stage 1: build React app
FROM node:18-alpine AS build

WORKDIR /app

# Create minimal package.json inside container
RUN npm init -y && \
    npm install react react-dom vite

# Copy only your React file
COPY App.jsx ./src/App.jsx

# Create index.html and entrypoint dynamically
RUN echo '<!DOCTYPE html><html><head><meta charset="UTF-8"><title>React App</title></head><body><div id="root"></div><script type="module" src="/main.jsx"></script></body></html>' > index.html \
 && echo 'import React from "react"; import { createRoot } from "react-dom/client"; import App from "./src/App.jsx"; const root = createRoot(document.getElementById("root")); root.render(<App />);' > main.jsx

# Build React app
RUN npx vite build

# Stage 2: serve with nginx
FROM nginx:alpine
COPY --from=build /app/dist /usr/share/nginx/html

EXPOSE 80
CMD ["nginx", "-g", "daemon off;"]
