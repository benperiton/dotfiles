function reset-docker --description "Remove all containers, images, volumes and networks"
    docker stop (docker ps -aq) 2>/dev/null
    docker rm -f (docker ps -aq) 2>/dev/null
    docker rmi -f (docker images -aq) 2>/dev/null
    docker volume rm -f (docker volume ls -q) 2>/dev/null
    docker network rm (docker network ls -q) 2>/dev/null
    echo "Docker reset complete"
end
