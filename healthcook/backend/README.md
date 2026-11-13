# backend (Node.js + Express): rules, API, business logic

    cd backend
    copy .env.example .env            (Mac/Linux: cp .env.example .env) then fill in the values
    npm install
    npm test                          (unit tests need no database and no packages)
    npm run dev                       (http://localhost:3000, needs the packages)

Rules live in src/services/rules/, the machine learning client in src/services/ml/, and the pipeline
that combines them in src/services/recommendation.service.js. Most routes return 501 (not implemented)
until you build them. Never commit .env.
If `npm install` fails on bcrypt, install the Node.js "LTS" version and Windows build tools, or ask for the bcryptjs swap.
