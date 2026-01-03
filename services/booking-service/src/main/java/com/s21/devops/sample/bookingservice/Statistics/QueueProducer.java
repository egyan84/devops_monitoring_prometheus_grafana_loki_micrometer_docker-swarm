package com.s21.devops.sample.bookingservice.Statistics;

import com.fasterxml.jackson.core.JsonProcessingException;
import com.fasterxml.jackson.databind.ObjectMapper;
import com.s21.devops.sample.bookingservice.Communication.BookingStatisticsMessage;
import org.springframework.amqp.rabbit.core.RabbitTemplate;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.stereotype.Component;

import io.micrometer.core.instrument.Counter;
import io.micrometer.core.instrument.MeterRegistry;

@Component
public class QueueProducer {

    private final String fanoutExchange;
    private final RabbitTemplate rabbitTemplate;
    private final ObjectMapper objectMapper;
    private final Counter messagesSent;

    @Autowired
    public QueueProducer(
        @Value("${fanout.exchange}") String fanoutExchange,
        RabbitTemplate rabbitTemplate,
        MeterRegistry meterRegistry) {

        this.fanoutExchange = fanoutExchange;
        this.rabbitTemplate = rabbitTemplate;
        this.objectMapper = new ObjectMapper();

        this.messagesSent = meterRegistry.counter("rabbitmq_messages_sent_total", "service", "booking");
    }

    public void putStatistics(BookingStatisticsMessage bookingStatisticsMessage) throws JsonProcessingException {
        System.out.println("Sending message...");
        rabbitTemplate.setExchange(fanoutExchange);
        rabbitTemplate.convertAndSend(objectMapper.writeValueAsString(bookingStatisticsMessage));
        messagesSent.increment();
        System.out.println("Message was sent successfully!");
    }
}
