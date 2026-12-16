class ApiUrls {

    // static const String baseUrl = "https://www.tradingfloors.shop/api";
    // static const String websocketUrl = "wss://www.tradingfloors.shop/ws/trading";

  static const String baseUrl = "http://192.168.1.15:5001/api";
  static const String websocketUrl = "ws://192.168.1.15:5001/ws/trading";

  // https://www.tradingfloors.in/api

  static const allCoins = "/market/all";
  static const gainers = "/market/gainers";
  static const losers = "/market/losers";
  static const trending = "/market/trending";
  static const newCoins = "/market/new";
  static const String favorites = '/market/favorites';
  static const String toggleFavorite = '/market/favorites/toggle';
  static const String leverage = '/binance/leverage';

  //------------------------
  //Binance Url
  //------------------------

  static const getPairs = "/binance/pairs";
  static const getCandles = "/binance/candles";
  static const getContractInfo = "/binance/contract-info";

//------------------------
//Trading
//------------------------
  static const tradingAccount = "/trading/accounts";
  static const tradingPositions = "/trading/positions";

//Market Execution
  static const marketOrder = "/trading/orders/market";


//Limit Execution
  static const limitOrder = "/trading/orders/limit";

//Open Order
  static const String openLimitOrders = '/trading/orders/open';
//Modify Order
  static const String modifyLimitOrders = '/trading/orders';


  // Trading History
  static const String orderHistory = '/trading/orders/history';
  static const String tradingHistory = '/trading/orders/trading-history';
  static const String positionHistory = '/trading/orders/positions/history';

  //------------------------
// Wallet
//------------------------

  static const String walletOverview = '/wallet/overview';
  static const String walletTransactions = '/wallet/transactions';
  static const String walletTrades = '/wallet/trades';

  //------------------------
// Content Pages
//------------------------
  static const String termsCondition = '/content-pages/terms-condition';
  static const String privacyPolicy = '/content-pages/privacy-policy';
  static const String refundPolicy = '/content-pages/refund-policy';
  static const String rewardReferralPolicy = '/content-pages/reward-referral-policy';
  static const String subscriptionPolicy = '/content-pages/subscription-topup';
  static const String faq = '/content-pages/faq';
  static const String aboutUs = '/content-pages/about-us';

// ------------------------
// Authentication
// ------------------------

  static const String register = '/auth/register';
  static const String verifyEmail = '/auth/verify-email';
  static const String resendVerification = '/auth/resend-verification';
  static const String login = '/auth/login';
  static const String refresh = '/auth/refresh';
  static const String logout = '/auth/logout';
  static const String forgotPassword = '/auth/forgot-password';
  static const String verifyResetOtp = '/auth/verify-reset-otp';
  static const String resetPassword = '/auth/reset-password';
  static const String contactUs = '/contact-us';

  // Market Overview
  static const String globalMarketOverview = "/market/overview/global";
  static const String fearGreedIndex = "/market/fear-greed";
  static const String marketCapHistory = "/market/overview/history";


  // Position Mode
  static const String positionModeEligibility = '/trading/accounts';

  static const String idempotencyStatus = '/trading/orders/idempotency';


}
