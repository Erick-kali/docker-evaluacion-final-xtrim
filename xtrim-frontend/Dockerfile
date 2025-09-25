FROM node:20

WORKDIR /app

COPY package*.json ./
RUN npm install

COPY . .

EXPOSE 3000

# Para desarrollo - hot reload
CMD ["npm", "run", "dev"]