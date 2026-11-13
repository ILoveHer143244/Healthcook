const express = require('express');
const cors = require('cors');
const requestLogger = require('./middleware/requestLogger');
const errorHandler = require('./middleware/errorHandler');

const app = express();
app.use(cors());
app.use(express.json());
app.use(requestLogger);

app.get('/api/health', (req, res) => res.json({ status: 'ok' }));

app.use('/api/auth', require('./routes/auth.routes'));
app.use('/api/profile', require('./routes/profile.routes'));
app.use('/api/recipes', require('./routes/recipes.routes'));
app.use('/api/ingredients', require('./routes/ingredients.routes'));
app.use('/api/scan', require('./routes/scan.routes'));
app.use('/api/meal-plans', require('./routes/mealplan.routes'));
app.use('/api/saved-recipes', require('./routes/saved.routes'));
app.use('/api/shopping-list', require('./routes/shoppingList.routes'));
app.use('/api/wellness', require('./routes/wellness.routes'));
app.use('/api/admin', require('./routes/admin.routes'));   // admin, super_admin, reviewer

app.use(errorHandler);
module.exports = app;
