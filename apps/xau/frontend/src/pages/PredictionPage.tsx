import { useState } from 'react'
import { Brain, TrendingUp, TrendingDown, AlertCircle } from 'lucide-react'
import { predictPrice, compareModels, PredictionResult } from '../services/api'

export default function PredictionPage() {
  const [loading, setLoading] = useState(false)
  const [result, setResult] = useState<PredictionResult | null>(null)
  const [comparison, setComparison] = useState<any>(null)
  const [modelType, setModelType] = useState('xgboost')
  const [horizon, setHorizon] = useState(1)
  const [error, setError] = useState<string | null>(null)

  const runPrediction = async () => {
    try {
      setLoading(true)
      setError(null)
      const data = await predictPrice('XAUUSD', modelType, horizon)
      setResult(data)
    } catch (err) {
      setError('Failed to run prediction')
      console.error(err)
    } finally {
      setLoading(false)
    }
  }

  const runComparison = async () => {
    try {
      setLoading(true)
      setError(null)
      const data = await compareModels('XAUUSD')
      setComparison(data.comparison)
    } catch (err) {
      setError('Failed to compare models')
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

  return (
    <div className="space-y-6">
      <div>
        <h2 className="text-2xl font-bold text-gray-900">AI Prediction</h2>
        <p className="text-gray-600">Machine learning models for gold price forecasting</p>
      </div>

      {/* Controls */}
      <div className="card">
        <div className="grid grid-cols-1 md:grid-cols-3 gap-4 mb-4">
          <div>
            <label className="block text-sm font-medium text-gray-700 mb-2">Model Type</label>
            <select
              value={modelType}
              onChange={(e) => setModelType(e.target.value)}
              className="w-full px-3 py-2 border border-gray-300 rounded-lg text-sm focus:ring-2 focus:ring-gold-500 focus:border-gold-500"
            >
              <option value="xgboost">XGBoost</option>
              <option value="random_forest">Random Forest</option>
            </select>
          </div>
          <div>
            <label className="block text-sm font-medium text-gray-700 mb-2">Prediction Horizon</label>
            <select
              value={horizon}
              onChange={(e) => setHorizon(Number(e.target.value))}
              className="w-full px-3 py-2 border border-gray-300 rounded-lg text-sm focus:ring-2 focus:ring-gold-500 focus:border-gold-500"
            >
              <option value={1}>1 Day</option>
              <option value={3}>3 Days</option>
              <option value={5}>5 Days</option>
              <option value={7}>7 Days</option>
            </select>
          </div>
          <div className="flex items-end">
            <button
              onClick={runPrediction}
              disabled={loading}
              className="w-full btn-primary flex items-center justify-center gap-2"
            >
              {loading ? (
                <div className="animate-spin rounded-full h-4 w-4 border-b-2 border-white"></div>
              ) : (
                <Brain className="w-4 h-4" />
              )}
              Run Prediction
            </button>
          </div>
        </div>

        <button
          onClick={runComparison}
          disabled={loading}
          className="btn-secondary w-full md:w-auto"
        >
          Compare Models
        </button>
      </div>

      {error && (
        <div className="card bg-red-50 border border-red-200 flex items-center gap-3">
          <AlertCircle className="w-5 h-5 text-red-600" />
          <p className="text-red-700">{error}</p>
        </div>
      )}

      {/* Prediction Result */}
      {result && (
        <div className="card bg-gradient-to-br from-blue-50 to-white border border-blue-200">
          <div className="flex items-center gap-3 mb-4">
            <div className="p-2 bg-blue-100 rounded-lg">
              <Brain className="w-5 h-5 text-blue-600" />
            </div>
            <div>
              <h3 className="font-semibold text-gray-900">Prediction Result</h3>
              <p className="text-sm text-gray-600">{result.model_type} model</p>
            </div>
          </div>

          <div className="grid grid-cols-1 md:grid-cols-2 gap-6">
            <div>
              <p className="text-sm text-gray-600 mb-1">Current Price</p>
              <p className="text-2xl font-bold text-gray-900">{formatPrice(result.prediction.last_price)}</p>
            </div>
            <div>
              <p className="text-sm text-gray-600 mb-1">Predicted Price ({result.horizon} day(s))</p>
              <div className="flex items-center gap-2">
                <p className="text-2xl font-bold text-gray-900">{formatPrice(result.prediction.prediction)}</p>
                {result.prediction.prediction > result.prediction.last_price ? (
                  <TrendingUp className="w-5 h-5 text-green-600" />
                ) : (
                  <TrendingDown className="w-5 h-5 text-red-600" />
                )}
              </div>
              <p className={`text-sm font-medium ${
                result.prediction.prediction > result.prediction.last_price ? 'text-green-600' : 'text-red-600'
              }`}>
                {((result.prediction.prediction - result.prediction.last_price) / result.prediction.last_price * 100).toFixed(2)}%
              </p>
            </div>
          </div>

          {result.prediction.confidence && (
            <div className="mt-4">
              <p className="text-sm text-gray-600 mb-2">Confidence</p>
              <div className="w-full bg-gray-200 rounded-full h-2">
                <div
                  className="bg-blue-600 h-2 rounded-full"
                  style={{ width: `${result.prediction.confidence * 100}%` }}
                ></div>
              </div>
              <p className="text-sm text-gray-600 mt-1">{(result.prediction.confidence * 100).toFixed(1)}%</p>
            </div>
          )}

          {/* Model Metrics */}
          {result.metrics && (
            <div className="mt-6 pt-4 border-t border-gray-200">
              <h4 className="font-medium text-gray-900 mb-3">Model Performance</h4>
              <div className="grid grid-cols-2 md:grid-cols-4 gap-4">
                {result.metrics.rmse && (
                  <div className="bg-white p-3 rounded-lg">
                    <p className="text-xs text-gray-600">RMSE</p>
                    <p className="font-semibold text-gray-900">{result.metrics.rmse.toFixed(4)}</p>
                  </div>
                )}
                {result.metrics.mape && (
                  <div className="bg-white p-3 rounded-lg">
                    <p className="text-xs text-gray-600">MAPE</p>
                    <p className="font-semibold text-gray-900">{result.metrics.mape.toFixed(2)}%</p>
                  </div>
                )}
                {result.metrics.accuracy && (
                  <div className="bg-white p-3 rounded-lg">
                    <p className="text-xs text-gray-600">Accuracy</p>
                    <p className="font-semibold text-gray-900">{(result.metrics.accuracy * 100).toFixed(2)}%</p>
                  </div>
                )}
                <div className="bg-white p-3 rounded-lg">
                  <p className="text-xs text-gray-600">Test Samples</p>
                  <p className="font-semibold text-gray-900">{result.metrics.test_samples}</p>
                </div>
              </div>
            </div>
          )}

          <p className="text-xs text-gray-400 mt-4">
            Prediction time: {new Date(result.prediction.timestamp).toLocaleString()}
          </p>
        </div>
      )}

      {/* Model Comparison */}
      {comparison && (
        <div className="card">
          <h3 className="font-semibold text-gray-900 mb-4">Model Comparison</h3>
          <div className="grid grid-cols-1 md:grid-cols-2 gap-4">
            {Object.entries(comparison).map(([name, data]: [string, any]) => (
              <div key={name} className="border border-gray-200 rounded-lg p-4">
                <h4 className="font-medium text-gray-900 capitalize mb-2">{name.replace('_', ' ')}</h4>
                <div className="space-y-2 text-sm">
                  {data.metrics.rmse && (
                    <div className="flex justify-between">
                      <span className="text-gray-600">RMSE</span>
                      <span className="font-medium">{data.metrics.rmse.toFixed(4)}</span>
                    </div>
                  )}
                  {data.metrics.mape && (
                    <div className="flex justify-between">
                      <span className="text-gray-600">MAPE</span>
                      <span className="font-medium">{data.metrics.mape.toFixed(2)}%</span>
                    </div>
                  )}
                  {data.metrics.accuracy && (
                    <div className="flex justify-between">
                      <span className="text-gray-600">Accuracy</span>
                      <span className="font-medium">{(data.metrics.accuracy * 100).toFixed(2)}%</span>
                    </div>
                  )}
                </div>
              </div>
            ))}
          </div>
        </div>
      )}

      {/* Disclaimer */}
      <div className="card bg-yellow-50 border border-yellow-200">
        <div className="flex items-start gap-3">
          <AlertCircle className="w-5 h-5 text-yellow-600 flex-shrink-0 mt-0.5" />
          <div>
            <h4 className="font-medium text-yellow-800">Disclaimer</h4>
            <p className="text-sm text-yellow-700 mt-1">
              These predictions are for demonstration purposes only. Machine learning models 
              cannot guarantee future price movements. Always do your own research before 
              making trading decisions.
            </p>
          </div>
        </div>
      </div>
    </div>
  )
}
