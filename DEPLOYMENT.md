# SomniSwap - Vercel Deployment Guide

## 🚀 Deploy to Vercel

### Prerequisites
- GitHub account
- Vercel account (free)
- Node.js 18+ installed locally

### Quick Deploy

[![Deploy with Vercel](https://vercel.com/button)](https://vercel.com/new/clone?repository-url=https://github.com/your-username/somniswap&project-name=somniswap&repository-name=somniswap)

### Manual Deployment

1. **Push to GitHub**
   ```bash
   git add .
   git commit -m "feat: prepare for Vercel deployment"
   git push origin main
   ```

2. **Connect to Vercel**
   - Go to [vercel.com](https://vercel.com)
   - Click "New Project"
   - Import your GitHub repository
   - Set root directory to `app/`

3. **Configure Environment Variables**
   
   In Vercel dashboard, add these environment variables:
   
   ```env
   NEXT_PUBLIC_APP_NAME=SomniSwap
   NEXT_PUBLIC_APP_DESCRIPTION=High-Speed DEX on Somnia Network
   NEXT_PUBLIC_DEFAULT_CHAIN_ID=50312
   NEXT_PUBLIC_ENABLE_TESTNETS=true
   NEXT_PUBLIC_IS_DEVELOPMENT=false
   ```

4. **Deploy**
   - Click "Deploy"
   - Wait for build to complete
   - Your app will be live at `https://your-project.vercel.app`

### Build Settings

- **Framework Preset**: Next.js
- **Root Directory**: `app/`
- **Build Command**: `npm run build`
- **Output Directory**: `.next`
- **Install Command**: `npm install`
- **Node.js Version**: 18.x

### Environment Variables Setup

#### Required Variables:
```env
NEXT_PUBLIC_APP_NAME=SomniSwap
NEXT_PUBLIC_APP_DESCRIPTION=High-Speed DEX on Somnia Network
NEXT_PUBLIC_DEFAULT_CHAIN_ID=50312
```

#### Optional (for full Web3 functionality):
```env
NEXT_PUBLIC_FACTORY_ADDRESS=your_factory_address
NEXT_PUBLIC_ROUTER_ADDRESS=your_router_address
NEXT_PUBLIC_MASTERCHEF_ADDRESS=your_masterchef_address
NEXT_PUBLIC_SOMX_TOKEN_ADDRESS=your_somx_token_address
NEXT_PUBLIC_WALLETCONNECT_PROJECT_ID=your_project_id
```

### Post-Deployment

1. **Test the deployment**: Visit your Vercel URL
2. **Custom domain**: Add custom domain in Vercel dashboard
3. **Analytics**: Enable Vercel Analytics for performance monitoring
4. **Set up CI/CD**: Automatic deployments on git push

### Troubleshooting

#### Build Errors
- Check build logs in Vercel dashboard
- Ensure all dependencies are in `package.json`
- Verify environment variables are set correctly

#### Runtime Errors
- Check function logs in Vercel dashboard
- Ensure API routes are properly configured
- Verify external API keys and endpoints

### Performance Optimization

- **Images**: Use Next.js Image component for optimization
- **Fonts**: Preload custom fonts in `_document.tsx`
- **Bundle**: Use dynamic imports for heavy components
- **Caching**: Configure appropriate cache headers

### Security

- **Environment Variables**: Never commit secrets to git
- **CORS**: Configure proper CORS headers for API routes
- **CSP**: Set Content Security Policy headers
- **HTTPS**: Always use HTTPS (automatic with Vercel)

## Features Deployed

✅ **UI/UX**: Complete responsive design
✅ **Styling**: Tailwind CSS with dark theme
✅ **Components**: All React components
✅ **Routing**: Next.js app router
✅ **Web3**: Wallet connection (when dependencies installed)
✅ **State**: Zustand state management
✅ **Notifications**: Toast notifications

## Live Demo

Once deployed, your SomniSwap will include:

- 🔄 **Swap Interface**: Token trading interface
- 💧 **Liquidity Pools**: Pool creation and management
- 🌾 **Yield Farming**: Staking and rewards
- 📊 **Analytics**: DEX metrics and charts
- 🚰 **Faucet**: Test token distribution
- 💼 **Wallet**: Multi-wallet support

## Support

For deployment issues:
- Check [Vercel Documentation](https://vercel.com/docs)
- Review build logs
- Contact support via GitHub issues