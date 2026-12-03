package com.mxw.net.client.handlers.channel
{
   import com.mxw.data.cashshop.CashItemInfo;
   import com.mxw.data.cashshop.MoneyInfo;
   import com.mxw.data.cashshop.ShoppingCarItemInfo;
   import com.mxw.data.cashshop.TradedCashItemInfo;
   import com.mxw.net.client.ReceiveOpCodes;
   import com.mxw.net.client.handlers.AbstractProcessor;
   import com.mxw.net.client.handlers.RegisterInfo;
   import flash.utils.ByteArray;
   
   public final class CashShopProcessor extends AbstractProcessor
   {
      
      public function CashShopProcessor()
      {
         super();
      }
      
      public function handleShowHotGoodList(param1:ByteArray) : void
      {
         var i:int = 0;
         var sub:CashItemInfo = null;
         var bytes:ByteArray = param1;
         var totalNum:int = 0;
         var goodNum:int = 0;
         var goods:Array = [];
         try
         {
            totalNum = bytes.readInt();
            goodNum = bytes.readInt();
            i = 0;
            while(i < goodNum)
            {
               sub = new CashItemInfo();
               sub.decode(bytes);
               goods.push(sub);
               i++;
            }
         }
         catch(e:Error)
         {
            reportDecodingError(e);
            return;
         }
         if(channelListener)
         {
            channelListener.onCashHotGoodList(totalNum,goods);
         }
      }
      
      public function handleShowCategoryGoods(param1:ByteArray) : void
      {
         var i:int = 0;
         var sub:CashItemInfo = null;
         var bytes:ByteArray = param1;
         var totalNum:int = 0;
         var goodNum:int = 0;
         var goods:Array = [];
         try
         {
            totalNum = bytes.readInt();
            goodNum = bytes.readInt();
            i = 0;
            while(i < goodNum)
            {
               sub = new CashItemInfo();
               sub.decode(bytes);
               goods.push(sub);
               i++;
            }
         }
         catch(e:Error)
         {
            reportDecodingError(e);
            return;
         }
         if(channelListener)
         {
            channelListener.onCashCategoryGoodList(totalNum,goods);
         }
      }
      
      public function handleCashMoney(param1:ByteArray) : void
      {
         var bytes:ByteArray = param1;
         var money:MoneyInfo = new MoneyInfo();
         try
         {
            money.decode(bytes);
         }
         catch(e:Error)
         {
            reportDecodingError(e);
            return;
         }
         if(channelListener)
         {
            channelListener.onCashMoneyInfo(money);
         }
      }
      
      override public function getPacketHandlers() : Array
      {
         return [new RegisterInfo(ReceiveOpCodes.CS_SHOW_CASH_SHOP,this.handleShowCashShop),new RegisterInfo(ReceiveOpCodes.CS_MONEY,this.handleCashMoney),new RegisterInfo(ReceiveOpCodes.CS_SHOW_CATEGORY_LIST,this.handleShowCategoryGoods),new RegisterInfo(ReceiveOpCodes.CS_SHOW_SEARCH_LIST,this.handleShowSearchGoodList),new RegisterInfo(ReceiveOpCodes.CS_SHOW_HOT_LIST,this.handleShowHotGoodList),new RegisterInfo(ReceiveOpCodes.CS_CASH_ITEM_INFO,this.handleCashItemInfo),new RegisterInfo(ReceiveOpCodes.CS_UPDT_LAST_CASH_ITEM,this.handleUpdtCashShopItem),new RegisterInfo(ReceiveOpCodes.CS_UPDT_CATEGORY_CAPACITY,this.handlerUpdtCategoryCapacity),new RegisterInfo(ReceiveOpCodes.CS_UPDT_STORAGE_CAPACITY,this.handleUpdtStorageCapacity)];
      }
      
      public function handleShowSearchGoodList(param1:ByteArray) : void
      {
         var i:int = 0;
         var sub:CashItemInfo = null;
         var bytes:ByteArray = param1;
         var totalNum:int = 0;
         var goodNum:int = 0;
         var goods:Array = [];
         try
         {
            totalNum = bytes.readInt();
            goodNum = bytes.readInt();
            i = 0;
            while(i < goodNum)
            {
               sub = new CashItemInfo();
               sub.decode(bytes);
               goods.push(sub);
               i++;
            }
         }
         catch(e:Error)
         {
            reportDecodingError(e);
            return;
         }
         if(channelListener)
         {
            channelListener.onCashSearchGoodList(totalNum,goods);
         }
      }
      
      public function handleUpdtStorageCapacity(param1:ByteArray) : void
      {
         var bytes:ByteArray = param1;
         var capacity:int = 0;
         try
         {
            capacity = bytes.readInt();
         }
         catch(e:Error)
         {
            reportDecodingError(e);
            return;
         }
         if(channelListener)
         {
            channelListener.onCashUpdtStorageCapacity(capacity);
         }
      }
      
      public function handleCashItemInfo(param1:ByteArray) : void
      {
         var bytes:ByteArray = param1;
         var item:CashItemInfo = new CashItemInfo();
         try
         {
            item.decode(bytes);
         }
         catch(e:Error)
         {
            reportDecodingError(e);
            return;
         }
         if(channelListener)
         {
            channelListener.onCashItemInfo(item);
         }
      }
      
      public function handlerUpdtCategoryCapacity(param1:ByteArray) : void
      {
         var bytes:ByteArray = param1;
         var capacity:int = 0;
         try
         {
            capacity = bytes.readInt();
         }
         catch(e:Error)
         {
            reportDecodingError(e);
            return;
         }
         if(channelListener)
         {
            channelListener.onCashUpdtCategoryCapacity(capacity);
         }
      }
      
      public function handleShowCashShop(param1:ByteArray) : void
      {
         var mainSub:CashItemInfo = null;
         var hotSub:CashItemInfo = null;
         var tradedSub:TradedCashItemInfo = null;
         var carSub:ShoppingCarItemInfo = null;
         var bytes:ByteArray = param1;
         var money:MoneyInfo = new MoneyInfo();
         var mainTotalNum:int = 0;
         var mainGoodNum:int = 0;
         var mainGoods:Array = [];
         var hotTotalNum:int = 0;
         var hotGoodNum:int = 0;
         var hotGoods:Array = [];
         var tradedGoodNum:int = 0;
         var tradedGoods:Array = [];
         var carGoodNum:int = 0;
         var carGoods:Array = [];
         var i:int = 0;
         try
         {
            money.decode(bytes);
            mainTotalNum = bytes.readInt();
            mainGoodNum = bytes.readInt();
            i = 0;
            while(i < mainGoodNum)
            {
               mainSub = new CashItemInfo();
               mainSub.decode(bytes);
               mainGoods.push(mainSub);
               i++;
            }
            hotTotalNum = bytes.readInt();
            hotGoodNum = bytes.readInt();
            i = 0;
            while(i < hotGoodNum)
            {
               hotSub = new CashItemInfo();
               hotSub.decode(bytes);
               hotGoods.push(hotSub);
               i++;
            }
            tradedGoodNum = bytes.readInt();
            i = 0;
            while(i < tradedGoodNum)
            {
               tradedSub = new TradedCashItemInfo();
               tradedSub.decode(bytes);
               tradedGoods.push(tradedSub);
               i++;
            }
            carGoodNum = bytes.readInt();
            i = 0;
            while(i < tradedGoodNum)
            {
               carSub = new ShoppingCarItemInfo();
               carSub.decode(bytes);
               carGoods.push(carSub);
               i++;
            }
         }
         catch(e:Error)
         {
            reportDecodingError(e);
            return;
         }
         if(channelListener)
         {
            channelListener.onCashMoneyInfo(money);
            channelListener.onCashCategoryGoodList(mainTotalNum,mainGoods);
            channelListener.onCashHotGoodList(hotTotalNum,hotGoods);
         }
      }
      
      public function handleUpdtCashShopItem(param1:ByteArray) : void
      {
         var bytes:ByteArray = param1;
         var type:int = 0;
         var item:CashItemInfo = new CashItemInfo();
         try
         {
            type = bytes.readInt();
            item.decode(bytes);
         }
         catch(e:Error)
         {
            reportDecodingError(e);
            return;
         }
         if(channelListener)
         {
            channelListener.onCashUpdtGoodInfo(type,item);
         }
      }
   }
}

