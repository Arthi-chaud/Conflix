module Conflix.Common.Mq (
    -- * Handle
    MqHandle,

    -- * Send message
    sendToMq,

    -- * Resource management
    withMq,
    connectToMq,
    closeMqConnection,
) where

import Conflix.Common.Env
import Conflix.Common.Logger
import Control.Exception
import Control.Monad
import qualified Data.Aeson as Aeson
import qualified Data.Text as T
import qualified Network.AMQP as AMQP

data MqHandle = MqHandle
    { connection :: AMQP.Connection
    , channel :: AMQP.Channel
    , routingKey :: T.Text
    , exchangeName :: T.Text
    }

queueName :: T.Text
queueName = "conflix.events"

-- | Wrapper around 'connectToMq' and 'closeMqConnection'
withMq :: Logger -> (MqHandle -> IO ()) -> IO ()
withMq logger action = do
    mq <- connectToMq
    logger LogInfo "Connection to message queue successful" []
    action mq `finally` do
        closeMqConnection mq
        logger LogInfo "Closed connection to message queue" []

connectToMq :: IO MqHandle
connectToMq = do
    mqHost <- getEnvNotNull "RABBITMQ_HOST"
    mqUser <- T.pack <$> getEnvNotNull "RABBITMQ_USER"
    mqPass <- T.pack <$> getEnvNotNull "RABBITMQ_PASSWORD"
    connection <- AMQP.openConnection mqHost "/" mqUser mqPass
    channel <- AMQP.openChannel connection
    void $ AMQP.declareQueue channel queueOptions
    AMQP.declareExchange channel exchange
    AMQP.bindQueue channel queueName exchangeName "myKey"
    pure MqHandle{..}
  where
    routingKey = exchangeName
    exchangeName = queueName <> ".exchange"
    exchange = AMQP.newExchange{AMQP.exchangeName = exchangeName, AMQP.exchangeType = "topic"}
    queueOptions = AMQP.newQueue{AMQP.queueName = queueName, AMQP.queuePassive = True, AMQP.queueDurable = True}

sendToMq :: Aeson.Object -> MqHandle -> IO ()
sendToMq payload MqHandle{..} =
    void $
        AMQP.publishMsg channel exchangeName routingKey $
            AMQP.newMsg{AMQP.msgDeliveryMode = Just AMQP.Persistent, AMQP.msgBody = Aeson.encode payload}

closeMqConnection :: MqHandle -> IO ()
closeMqConnection MqHandle{..} = do
    AMQP.closeChannel channel
    AMQP.closeConnection connection
