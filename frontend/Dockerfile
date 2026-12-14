# Stage 1: Serve the pre-built frontend using Nginx
FROM nginx:1

# Copy frontend assets built natively on the host
COPY ./frontend/dist/ /usr/share/nginx/html/

# Configure Nginx reverse proxy
COPY ./frontend/nginx.conf /etc/nginx/conf.d/default.conf
COPY ./frontend/nginx-backend-not-found.conf /etc/nginx/extra-conf.d/backend-not-found.conf
