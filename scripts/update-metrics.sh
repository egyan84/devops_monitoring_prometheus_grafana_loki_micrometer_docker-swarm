#!/bin/sh
while true; do
  container_count=$(docker node ls -q | xargs -I {} docker node ps {} --filter "desired-state=running" 2>/dev/null | grep -v "NAME" | wc -l)
  node_count=$(docker node ls -q 2>/dev/null | wc -l)
  stack_count=$(docker stack ls 2>/dev/null | grep -v "NAME" | wc -l)

  tmpfile=$(mktemp /metrics/.temp.XXXXXX)

  cat > "$tmpfile" <<EOF
# HELP container_count Total running containers in cluster
# TYPE container_count gauge
container_count $container_count

# HELP node_count Total number of swarm nodes
# TYPE node_count gauge
node_count $node_count

# HELP stack_count Number of Docker stacks
# TYPE stack_count gauge
stack_count $stack_count

EOF

  timeout 4s docker stats --no-stream --format "{{.Name}}\t{{.CPUPerc}}" 2>/dev/null | head -n 30 | \
    grep -v "NAME" | head -20 | while IFS=$'\t' read -r name cpu; do
      [ -z "$name" ] && continue
      service=$(echo "$name" | sed 's/\.[0-9]\+\.[a-z0-9]\+$//')
      cpu_ratio=$(echo "$cpu" | sed 's/%//' | awk '{print $1/100}' 2>/dev/null || echo 0)
      printf 'service_cpu_usage_ratio{service="%s"} %s\n' "$service" "$cpu_ratio"
    done >> "$tmpfile"

  mv "$tmpfile" /metrics/container_count.prom

  sleep 15
done
