const http = require('http');
const https = require('https');

const TARGET_HOST = 'open.bigmodel.cn';
const TARGET_PORT = 443;
const PROXY_PORT = 8080;

const server = http.createServer((req, res) => {
  let body = '';
  
  req.on('data', chunk => {
    body += chunk.toString();
  });
  
  req.on('end', () => {
    try {
      const parsedBody = JSON.parse(body);
      
      // 将 system 消息合并到第一条 user 消息
      if (parsedBody.messages && parsedBody.messages.length > 0) {
        const systemMessages = parsedBody.messages.filter(m => m.role === 'system');
        const nonSystemMessages = parsedBody.messages.filter(m => m.role !== 'system');
        
        if (systemMessages.length > 0) {
          const systemContent = systemMessages.map(m => m.content).join('\n\n');
          
          // 找到第一条 user 消息
          const firstUserIndex = nonSystemMessages.findIndex(m => m.role === 'user');
          
          if (firstUserIndex !== -1) {
            // 将 system 内容合并到第一条 user 消息
            nonSystemMessages[firstUserIndex].content = 
              `[系统指令]\n${systemContent}\n\n[用户消息]\n${nonSystemMessages[firstUserIndex].content}`;
          } else {
            // 如果没有 user 消息，创建一个
            nonSystemMessages.unshift({
              role: 'user',
              content: `[系统指令]\n${systemContent}`
            });
          }
        }
        
        parsedBody.messages = nonSystemMessages;
      }
      
      const newBody = JSON.stringify(parsedBody);
      
      const options = {
        hostname: TARGET_HOST,
        port: TARGET_PORT,
        path: req.url,
        method: 'POST',
        headers: {
          ...req.headers,
          host: TARGET_HOST,
          'content-length': Buffer.byteLength(newBody)
        }
      };
      
      const proxyReq = https.request(options, (proxyRes) => {
        res.writeHead(proxyRes.statusCode, proxyRes.headers);
        proxyRes.pipe(res);
      });
      
      proxyReq.on('error', (e) => {
        res.writeHead(500);
        res.end(JSON.stringify({ error: e.message }));
      });
      
      proxyReq.write(newBody);
      proxyReq.end();
      
    } catch (e) {
      res.writeHead(400);
      res.end(JSON.stringify({ error: e.message }));
    }
  });
});

server.listen(PROXY_PORT, () => {
  console.log(`代理服务器运行在 http://localhost:${PROXY_PORT}`);
  console.log(`请将 ANTHROPIC_BASE_URL 设置为 http://localhost:${PROXY_PORT}/api/anthropic`);
});
