import Head from 'next/head'

export default function Simple() {
  return (
    <>
      <Head>
        <title>SomniSwap - Simple Test</title>
        <meta name="description" content="SomniSwap Simple Frontend Test" />
        <meta name="viewport" content="width=device-width, initial-scale=1" />
      </Head>
      
      <div className="min-h-screen bg-gradient-to-br from-gray-900 via-blue-900 to-purple-900">
        {/* Header */}
        <header className="border-b border-gray-800">
          <div className="max-w-7xl mx-auto px-4 sm:px-6 lg:px-8">
            <div className="flex justify-between items-center h-16">
              <div className="flex items-center space-x-8">
                <h1 className="text-2xl font-bold bg-gradient-to-r from-blue-400 to-purple-400 bg-clip-text text-transparent">
                  SomniSwap
                </h1>
                <nav className="hidden md:flex space-x-6">
                  <a href="#" className="text-gray-300 hover:text-white px-3 py-2 rounded-md font-medium transition-colors">
                    Swap
                  </a>
                  <a href="#" className="text-gray-300 hover:text-white px-3 py-2 rounded-md font-medium transition-colors">
                    Pools
                  </a>
                  <a href="#" className="text-gray-300 hover:text-white px-3 py-2 rounded-md font-medium transition-colors">
                    Farms
                  </a>
                  <a href="#" className="text-gray-300 hover:text-white px-3 py-2 rounded-md font-medium transition-colors">
                    Analytics
                  </a>
                  <a href="#" className="text-gray-300 hover:text-white px-3 py-2 rounded-md font-medium transition-colors">
                    Faucet
                  </a>
                </nav>
              </div>
              <button className="bg-gradient-to-r from-blue-500 to-purple-600 hover:from-blue-600 hover:to-purple-700 text-white font-medium py-2 px-4 rounded-lg transition-all duration-200 transform hover:scale-105">
                Connect Wallet
              </button>
            </div>
          </div>
        </header>

        {/* Main Content */}
        <main className="flex-1 py-12">
          <div className="max-w-md mx-auto px-4">
            {/* Swap Card */}
            <div className="bg-gray-800/50 backdrop-blur-xl border border-gray-700 rounded-xl p-6 space-y-6">
              <div className="text-center">
                <h2 className="text-2xl font-bold text-white mb-2">Swap</h2>
                <p className="text-gray-400">Trade tokens instantly with low slippage</p>
              </div>

              {/* From Token */}
              <div className="space-y-2">
                <label className="text-sm font-medium text-gray-300">From</label>
                <div className="bg-gray-800 rounded-lg p-4">
                  <div className="flex justify-between items-center mb-2">
                    <button className="flex items-center space-x-2 bg-gray-700 hover:bg-gray-600 px-3 py-2 rounded-lg transition-colors">
                      <div className="w-6 h-6 bg-blue-500 rounded-full"></div>
                      <span className="font-medium text-white">ETH</span>
                      <svg className="w-4 h-4 text-gray-400" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                        <path strokeLinecap="round" strokeLinejoin="round" strokeWidth="2" d="M19 9l-7 7-7-7"></path>
                      </svg>
                    </button>
                    <div className="text-right">
                      <input 
                        type="text" 
                        placeholder="0.0" 
                        className="bg-transparent text-2xl font-semibold text-right w-full outline-none text-white"
                      />
                      <p className="text-sm text-gray-400">~$0.00</p>
                    </div>
                  </div>
                  <div className="flex justify-between text-sm text-gray-400">
                    <span>Balance: 0.0 ETH</span>
                    <button className="text-blue-400 hover:text-blue-300 transition-colors">MAX</button>
                  </div>
                </div>
              </div>

              {/* Swap Button */}
              <div className="flex justify-center">
                <button className="p-2 rounded-full bg-gray-700 hover:bg-gray-600 transition-colors">
                  <svg className="w-6 h-6 text-white" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                    <path strokeLinecap="round" strokeLinejoin="round" strokeWidth="2" d="M7 16V4m0 0L3 8m4-4l4 4m6 0v12m0 0l4-4m-4 4l-4-4"></path>
                  </svg>
                </button>
              </div>

              {/* To Token */}
              <div className="space-y-2">
                <label className="text-sm font-medium text-gray-300">To</label>
                <div className="bg-gray-800 rounded-lg p-4">
                  <div className="flex justify-between items-center mb-2">
                    <button className="flex items-center space-x-2 bg-gray-700 hover:bg-gray-600 px-3 py-2 rounded-lg transition-colors">
                      <div className="w-6 h-6 bg-green-500 rounded-full"></div>
                      <span className="font-medium text-white">USDC</span>
                      <svg className="w-4 h-4 text-gray-400" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                        <path strokeLinecap="round" strokeLinejoin="round" strokeWidth="2" d="M19 9l-7 7-7-7"></path>
                      </svg>
                    </button>
                    <div className="text-right">
                      <input 
                        type="text" 
                        placeholder="0.0" 
                        className="bg-transparent text-2xl font-semibold text-right w-full outline-none text-white"
                        readOnly
                      />
                      <p className="text-sm text-gray-400">~$0.00</p>
                    </div>
                  </div>
                  <div className="flex justify-between text-sm text-gray-400">
                    <span>Balance: 0.0 USDC</span>
                  </div>
                </div>
              </div>

              {/* Price Info */}
              <div className="bg-gray-800 rounded-lg p-3 space-y-2">
                <div className="flex justify-between text-sm">
                  <span className="text-gray-400">Rate</span>
                  <span className="text-white">1 ETH = 2,450.32 USDC</span>
                </div>
                <div className="flex justify-between text-sm">
                  <span className="text-gray-400">Price Impact</span>
                  <span className="text-green-400">0.01%</span>
                </div>
                <div className="flex justify-between text-sm">
                  <span className="text-gray-400">Slippage Tolerance</span>
                  <span className="text-white">0.5%</span>
                </div>
              </div>

              {/* Swap Button */}
              <button className="w-full bg-gradient-to-r from-blue-500 to-purple-600 hover:from-blue-600 hover:to-purple-700 text-white font-medium py-3 px-4 rounded-lg transition-all duration-200 transform hover:scale-105">
                ✅ Frontend Test Mode - UI Working!
              </button>
            </div>

            {/* Status Panel */}
            <div className="mt-8 bg-gray-800/50 backdrop-blur-xl border border-gray-700 rounded-xl p-6">
              <h3 className="text-xl font-bold mb-4 text-center text-white">Frontend Status</h3>
              <div className="space-y-3">
                <div className="flex justify-between items-center">
                  <span className="text-gray-300">Next.js App</span>
                  <span className="text-green-400 font-semibold">✅ Running</span>
                </div>
                <div className="flex justify-between items-center">
                  <span className="text-gray-300">Tailwind CSS</span>
                  <span className="text-green-400 font-semibold">✅ Active</span>
                </div>
                <div className="flex justify-between items-center">
                  <span className="text-gray-300">Responsive Design</span>
                  <span className="text-green-400 font-semibold">✅ Working</span>
                </div>
                <div className="flex justify-between items-center">
                  <span className="text-gray-300">Dark Theme</span>
                  <span className="text-green-400 font-semibold">✅ Enabled</span>
                </div>
                <div className="flex justify-between items-center">
                  <span className="text-gray-300">UI Components</span>
                  <span className="text-green-400 font-semibold">✅ Functional</span>
                </div>
              </div>
            </div>
          </div>
        </main>

        {/* Footer */}
        <footer className="border-t border-gray-800 py-8 mt-12">
          <div className="max-w-7xl mx-auto px-4 text-center">
            <p className="text-gray-400">&copy; 2024 SomniSwap. Built on Somnia Network.</p>
            <p className="text-sm text-gray-500 mt-2">Frontend Test Mode - Core UI Functional</p>
          </div>
        </footer>
      </div>
    </>
  )
}