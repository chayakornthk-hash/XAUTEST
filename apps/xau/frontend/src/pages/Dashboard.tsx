import { useEffect, useState } from 'react'
import { TrendingUp, TrendingDown, Activity, Clock, Database } from 'lucide-react'
import { fetchPrice, getSourceStats, PriceData } from '../services/api'

export default function Dashboard() {
  const [price, setPrice] = useState<PriceData | null>(null)
  const [stats, setStats] = useState<any>(null)
  const [loading, setLoading] = useState(true)
  const [error, setError] = useState<string | null>(null)

  useEffect(() => {
    loadData()
    const interval = setInterval(loadData, 30000) // Refresh every 30s
    return () => clearInterval(interval)
  }, [])

  const loadData = async () => {
    try {
      setError(null)
      const [priceData, statsData] = await Promise.all([
        fetchPrice('XAUUSD', 'yahoo'),
        getSourceStats()
      ])
      setPrice(priceData)
      setStats(statsData)
    } catch (err) {
      setError('Failed to load data')
      console.error(err)
    } finally {
      setLoading(false)
    }
  }

  const formatPrice = (price: number) => {
    return new Intl.NumberFormat('en-US', {
      style: 'currency',
      currency: 'USD',
      minimumFractionDigits: 2
    }).format(price)
  }

  if (loading) {
    return (
      <div className="flex items-center justify-center h-64">
        <div className="animate-spin rounded-full h-12 w-12 border-b-2 border-gold-600"></div>
      </div>
    )
  }

  if (error) {
    return (
      <div className="card bg-red-50 border border-red-200">
        <p className="text-red-700">{error}</p>
        <button onClick={loadData} className="btn-primary mt-4">Retry</button>
      </div>
    )
  }

  return (
    <div className="space-y-6">
      {/* Header */}
      <div>
        <h2 className="text-2xl font-bold text-gray-900">Dashboard</h2>
        <p className="text-gray-600">Real-time gold price analysis</p>
      </div>

      {/* Price Card */}
      {price && (
        <div className="card bg-gradient-to-br from-gold-50 to-white border border-gold-200">
          <div className="flex items-center justify-between">
            <div>
              <p className="text-sm text-gray-600 mb-1">XAU/USD</p>
              <p className="text-4xl font-bold text-gray-900">{formatPrice(price.price)}</p>
              <div className="flex items-center gap-2 mt-2">
                {price.change !== undefined && (
                  <>
                    {price.change >= 0 ? (
                      <TrendingUp className="w-5 h-5 text-green-600" />
                    ) : (
                      <TrendingDown className="w-5 h-5 text-red-600" />
                    )}
                    <span className={`font-medium ${price.change >= 0 ? 'text-green-600' : 'text-red-600'}`}>
                      {price.change >= 0 ? '+' : ''}{price.change.toFixed(2)} 
                      ({price.change_percent !== undefined ? `+${price.change_percent.toFixed(2)}%` : '0.00%'})
                    </span>
                  </>
                )}
              </div>
            </div>
            <div className="text-right">
              <div className="flex items-center gap-2 text-sm text-gray-500">
                <Database className="w-4 h-4" />
                <span>Source: {price.source}</span>
              </div>
              <div className="flex items-center gap-2 text-sm text-gray-500 mt-1">
                <Clock className="w-4 h-4" />
                <span>Latency: {price.latency_ms?.toFixed(0) || '-'} ms</span>
              </div>
              <p className="text-xs text-gray-400 mt-2">
                Last updated: {new Date(price.timestamp).toLocaleString()}
              </p>
            </div>
          </div>
        </div>
      )}

      {/* Stats Grid */}
      {stats && (
        <div className="grid grid-cols-1 md:grid-cols-2 gap-4">
          <div className="card">
            <div className="flex items-center gap-3 mb-4">
              <div className="p-2 bg-blue-100 rounded-lg">
                <Activity className="w-5 h-5 text-blue-600" />
              </div>
              <h3 className="font-semibold text-gray-900">Yahoo Finance</h3>
            </div>
            <div className="space-y-2 text-sm">
              <div className="flex justify-between">
                <span className="text-gray-600">Total Requests</span>
                <span className="font-medium">{stats.yahoo_finance.total_requests}</span>
              </div>
              <div className="flex justify-between">
                <span className="text-gray-600">Failed Requests</span>
                <span className="font-medium text-red-600">{stats.yahoo_finance.failed_requests}</span>
              </div>
              <div className="flex justify-between">
                <span className="text-gray-600">Success Rate</span>
                <span className="font-medium text-green-600">{stats.yahoo_finance.success_rate.toFixed(1)}%</span>
              </div>
              <div className="flex justify-between">
                <span className="text-gray-600">Avg Latency</span>
                <span className="font-medium">{stats.yahoo_finance.avg_latency_ms.toFixed(0)} ms</span>
              </div>
            </div>
          </div>

          <div className="card">
            <div className="flex items-center gap-3 mb-4">
              <div className="p-2 bg-purple-100 rounded-lg">
                <Activity className="w-5 h-5 text-purple-600" />
              </div>
              <h3 className="font-semibold text-gray-900">Alpha Vantage</h3>
            </div>
            <div className="space-y-2 text-sm">
              <div className="flex justify-between">
                <span className="text-gray-600">Total Requests</span>
                <span className="font-medium">{stats.alpha_vantage.total_requests}</span>
              </div>
              <div className="flex justify-between">
                <span className="text-gray-600">Failed Requests</span>
                <span className="font-medium text-red-600">{stats.alpha_vantage.failed_requests}</span>
              </div>
              <div className="flex justify-between">
                <span className="text-gray-600">Success Rate</span>
                <span className="font-medium text-green-600">{stats.alpha_vantage.success_rate.toFixed(1)}%</span>
              </div>
              <div className="flex justify-between">
                <span className="text-gray-600">Avg Latency</span>
                <span className="font-medium">{stats.alpha_vantage.avg_latency_ms.toFixed(0)} ms</span>
              </div>
            </div>
          </div>
        </div>
      )}

      {/* Development Info */}
      <div className="card bg-gray-50 border border-gray-200">
        <h3 className="font-semibold text-gray-900 mb-3">Development Status (PoC)</h3>
        <div className="grid grid-cols-1 md:grid-cols-3 gap-4 text-sm">
          <div className="flex items-center gap-2">
            <div className="w-2 h-2 bg-green-500 rounded-full"></div>
            <span className="text-gray-700">Yahoo Finance API</span>
          </div>
          <div className="flex items-center gap-2">
            <div className="w-2 h-2 bg-green-500 rounded-full"></div>
            <span className="text-gray-700">Alpha Vantage API</span>
          </div>
          <div className="flex items-center gap-2">
            <div className="w-2 h-2 bg-green-500 rounded-full"></div>
            <span className="text-gray-700">XGBoost/RF Models</span>
          </div>
        </div>
      </div>
    </div>
  )
}
