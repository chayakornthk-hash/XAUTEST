import { useState } from 'react'
import { Activity, Clock, CheckCircle, XCircle, Database } from 'lucide-react'
import { runBenchmark, BenchmarkResult } from '../services/api'

export default function BenchmarkPage() {
  const [loading, setLoading] = useState(false)
  const [results, setResults] = useState<any>(null)
  const [testRuns, setTestRuns] = useState(5)

  const startBenchmark = async () => {
    try {
      setLoading(true)
      const data = await runBenchmark(testRuns)
      setResults(data.results)
    } catch (err) {
      console.error(err)
    } finally {
      setLoading(false)
    }
  }

  return (
    <div className="space-y-6">
      <div>
        <h2 className="text-2xl font-bold text-gray-900">Data Source Benchmark</h2>
        <p className="text-gray-600">Compare performance of Yahoo Finance vs Alpha Vantage</p>
      </div>

      {/* Controls */}
      <div className="card flex flex-col sm:flex-row items-center gap-4">
        <div className="flex items-center gap-2">
          <label className="text-sm font-medium text-gray-700">Test Runs:</label>
          <input
            type="number"
            min={1}
            max={10}
            value={testRuns}
            onChange={(e) => setTestRuns(Number(e.target.value))}
            className="w-20 px-3 py-2 border border-gray-300 rounded-lg text-sm"
          />
        </div>
        <button
          onClick={startBenchmark}
          disabled={loading}
          className="btn-primary flex items-center gap-2"
        >
          {loading ? (
            <div className="animate-spin rounded-full h-4 w-4 border-b-2 border-white"></div>
          ) : (
            <Activity className="w-4 h-4" />
          )}
          {loading ? 'Running...' : 'Run Benchmark'}
        </button>
      </div>

      {/* Results */}
      {results && (
        <>
          {/* Yahoo Finance Results */}
          <div className="card">
            <div className="flex items-center gap-3 mb-6">
              <div className="p-2 bg-blue-100 rounded-lg">
                <Database className="w-5 h-5 text-blue-600" />
              </div>
              <div>
                <h3 className="font-semibold text-gray-900">Yahoo Finance</h3>
                <p className="text-sm text-gray-600">Free tier, 2000 requests/day</p>
              </div>
            </div>

            <div className="grid grid-cols-1 md:grid-cols-2 gap-6">
              {/* OHLCV Stats */}
              <div className="border border-gray-200 rounded-lg p-4">
                <h4 className="font-medium text-gray-900 mb-3 flex items-center gap-2">
                  <Clock className="w-4 h-4" />
                  OHLCV Fetch
                </h4>
                <div className="space-y-2 text-sm">
                  <div className="flex justify-between">
                    <span className="text-gray-600">Average</span>
                    <span className="font-medium">{results.yahoo_finance.ohlcv.latencies_ms.avg} ms</span>
                  </div>
                  <div className="flex justify-between">
                    <span className="text-gray-600">Min</span>
                    <span className="font-medium">{results.yahoo_finance.ohlcv.latencies_ms.min} ms</span>
                  </div>
                  <div className="flex justify-between">
                    <span className="text-gray-600">Max</span>
                    <span className="font-medium">{results.yahoo_finance.ohlcv.latencies_ms.max} ms</span>
                  </div>
                  <div className="flex justify-between">
                    <span className="text-gray-600">P95</span>
                    <span className="font-medium">{results.yahoo_finance.ohlcv.latencies_ms.p95} ms</span>
                  </div>
                  <div className="pt-2 border-t border-gray-100 flex justify-between">
                    <span className="text-gray-600">Success Rate</span>
                    <span className="font-medium text-green-600">{results.yahoo_finance.ohlcv.success_rate}%</span>
                  </div>
                </div>
              </div>

              {/* Realtime Stats */}
              <div className="border border-gray-200 rounded-lg p-4">
                <h4 className="font-medium text-gray-900 mb-3 flex items-center gap-2">
                  <Activity className="w-4 h-4" />
                  Realtime Price
                </h4>
                <div className="space-y-2 text-sm">
                  <div className="flex justify-between">
                    <span className="text-gray-600">Average</span>
                    <span className="font-medium">{results.yahoo_finance.realtime.latencies_ms.avg} ms</span>
                  </div>
                  <div className="flex justify-between">
                    <span className="text-gray-600">Min</span>
                    <span className="font-medium">{results.yahoo_finance.realtime.latencies_ms.min} ms</span>
                  </div>
                  <div className="flex justify-between">
                    <span className="text-gray-600">Max</span>
                    <span className="font-medium">{results.yahoo_finance.realtime.latencies_ms.max} ms</span>
                  </div>
                  <div className="flex justify-between">
                    <span className="text-gray-600">P95</span>
                    <span className="font-medium">{results.yahoo_finance.realtime.latencies_ms.p95} ms</span>
                  </div>
                  <div className="pt-2 border-t border-gray-100 flex justify-between">
                    <span className="text-gray-600">Success Rate</span>
                    <span className="font-medium text-green-600">{results.yahoo_finance.realtime.success_rate}%</span>
                  </div>
                </div>
              </div>
            </div>
          </div>

          {/* Alpha Vantage Results */}
          <div className="card">
            <div className="flex items-center gap-3 mb-6">
              <div className="p-2 bg-purple-100 rounded-lg">
                <Database className="w-5 h-5 text-purple-600" />
              </div>
              <div>
                <h3 className="font-semibold text-gray-900">Alpha Vantage</h3>
                <p className="text-sm text-gray-600">Free tier, 25 requests/day</p>
              </div>
            </div>

            <div className="grid grid-cols-1 md:grid-cols-2 gap-6">
              {/* OHLCV Stats */}
              <div className="border border-gray-200 rounded-lg p-4">
                <h4 className="font-medium text-gray-900 mb-3 flex items-center gap-2">
                  <Clock className="w-4 h-4" />
                  OHLCV Fetch
                </h4>
                <div className="space-y-2 text-sm">
                  <div className="flex justify-between">
                    <span className="text-gray-600">Average</span>
                    <span className="font-medium">{results.alpha_vantage.ohlcv.latencies_ms.avg} ms</span>
                  </div>
                  <div className="flex justify-between">
                    <span className="text-gray-600">Min</span>
                    <span className="font-medium">{results.alpha_vantage.ohlcv.latencies_ms.min} ms</span>
                  </div>
                  <div className="flex justify-between">
                    <span className="text-gray-600">Max</span>
                    <span className="font-medium">{results.alpha_vantage.ohlcv.latencies_ms.max} ms</span>
                  </div>
                  <div className="flex justify-between">
                    <span className="text-gray-600">P95</span>
                    <span className="font-medium">{results.alpha_vantage.ohlcv.latencies_ms.p95} ms</span>
                  </div>
                  <div className="pt-2 border-t border-gray-100 flex justify-between">
                    <span className="text-gray-600">Success Rate</span>
                    <span className={`font-medium ${results.alpha_vantage.ohlcv.success_rate >= 80 ? 'text-green-600' : 'text-yellow-600'}`}>
                      {results.alpha_vantage.ohlcv.success_rate}%
                    </span>
                  </div>
                </div>
              </div>

              {/* Realtime Stats */}
              <div className="border border-gray-200 rounded-lg p-4">
                <h4 className="font-medium text-gray-900 mb-3 flex items-center gap-2">
                  <Activity className="w-4 h-4" />
                  Realtime Price
                </h4>
                <div className="space-y-2 text-sm">
                  <div className="flex justify-between">
                    <span className="text-gray-600">Average</span>
                    <span className="font-medium">{results.alpha_vantage.realtime.latencies_ms.avg} ms</span>
                  </div>
                  <div className="flex justify-between">
                    <span className="text-gray-600">Min</span>
                    <span className="font-medium">{results.alpha_vantage.realtime.latencies_ms.min} ms</span>
                  </div>
                  <div className="flex justify-between">
                    <span className="text-gray-600">Max</span>
                    <span className="font-medium">{results.alpha_vantage.realtime.latencies_ms.max} ms</span>
                  </div>
                  <div className="flex justify-between">
                    <span className="text-gray-600">P95</span>
                    <span className="font-medium">{results.alpha_vantage.realtime.latencies_ms.p95} ms</span>
                  </div>
                  <div className="pt-2 border-t border-gray-100 flex justify-between">
                    <span className="text-gray-600">Success Rate</span>
                    <span className={`font-medium ${results.alpha_vantage.realtime.success_rate >= 80 ? 'text-green-600' : 'text-yellow-600'}`}>
                      {results.alpha_vantage.realtime.success_rate}%
                    </span>
                  </div>
                </div>
              </div>
            </div>
          </div>

          {/* Summary */}
          <div className="card bg-gray-50 border border-gray-200">
            <h3 className="font-semibold text-gray-900 mb-4">Recommendation Summary</h3>
            <div className="space-y-3">
              <div className="flex items-start gap-3">
                <CheckCircle className="w-5 h-5 text-green-600 flex-shrink-0 mt-0.5" />
                <div>
                  <p className="font-medium text-gray-900">Yahoo Finance (Recommended for MVP)</p>
                  <p className="text-sm text-gray-600">Higher rate limit (2000/day), generally lower latency, good for development and MVP.</p>
                </div>
              </div>
              <div className="flex items-start gap-3">
                <CheckCircle className="w-5 h-5 text-blue-600 flex-shrink-0 mt-0.5" />
                <div>
                  <p className="font-medium text-gray-900">Alpha Vantage (For Production)</p>
                  <p className="text-sm text-gray-600">More reliable for production with premium tier. Consider for Phase 2.</p>
                </div>
              </div>
            </div>
          </div>
        </>
      )}

      {!results && !loading && (
        <div className="card bg-gray-50 text-center py-12">
          <Activity className="w-12 h-12 text-gray-400 mx-auto mb-4" />
          <p className="text-gray-600">Run benchmark to see data source comparison</p>
        </div>
      )}
    </div>
  )
}
