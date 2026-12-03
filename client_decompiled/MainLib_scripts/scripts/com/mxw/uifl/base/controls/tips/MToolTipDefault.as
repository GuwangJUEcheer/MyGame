package com.mxw.uifl.base.controls.tips
{
   import com.mxw.common.API;
   import com.mxw.common.data.items.ItemFactory;
   import com.mxw.common.gameCommon.language.CN;
   import com.mxw.common.tools.ItemType;
   import com.mxw.common.tools.LangUtil;
   import com.mxw.common.tools.PicTool;
   import com.mxw.uifl.base.utils.BaseUtil;
   import flash.display.MovieClip;
   import flash.display.Sprite;
   import flash.events.TimerEvent;
   import flash.text.TextField;
   import flash.text.TextFieldAutoSize;
   import flash.text.TextFormat;
   import flash.text.TextFormatAlign;
   import flash.utils.Timer;
   
   public class MToolTipDefault extends MToolTipItem
   {
      
      public function MToolTipDefault()
      {
         super();
      }
      
      public static function createDefaultTip(param1:Object) : Sprite
      {
         var content4TF:TextField;
         var content4Text:String;
         var formatCenter:TextFormat;
         var itemName:String;
         var category:int;
         var bgHeight:int = 0;
         var titleFormat:TextFormat = null;
         var titleTF:TextField = null;
         var icon:MovieClip = null;
         var content1TF:TextField = null;
         var line:Sprite = null;
         var content5Text:String = null;
         var iconGrid:Sprite = null;
         var format2:TextFormat = null;
         var content2TF:TextField = null;
         var contentBaoShiTF:TextField = null;
         var priceText:String = null;
         var totalPrice:int = 0;
         var content5TF:TextField = null;
         var countDown:String = null;
         var timeOutTime:int = 0;
         var tick:Function = null;
         var tickComplete:Function = null;
         var time:Timer = null;
         var colorExpiration:uint = 0;
         var value:Object = param1;
         var background:Sprite = new ToolTip_background();
         bgHeight = PADDING;
         var leadingFormat:TextFormat = new TextFormat();
         leadingFormat.leading = 4;
         formatCenter = new TextFormat();
         formatCenter.align = TextFormatAlign.CENTER;
         formatCenter.leading = 4;
         titleFormat = new TextFormat();
         titleFormat.align = TextFormatAlign.CENTER;
         titleFormat.color = 16777215;
         titleFormat.size = 14;
         titleFormat.bold = true;
         category = ItemType.getTypeFromId(value.id);
         itemName = value.name ? value.name : "";
         titleTF = new TextField();
         titleTF.width = MAX_WIDTH;
         titleTF.height = 20;
         titleTF.x = PADDING;
         titleTF.y = bgHeight;
         titleTF.setTextFormat(titleFormat);
         titleTF.defaultTextFormat = titleFormat;
         titleTF.htmlText = "<font face=\'" + LangUtil.get("COMMON_FONT") + "\' size=\'14\'>" + itemName + "</font>";
         bgHeight += titleTF.height;
         background.addChild(titleTF);
         icon = PicTool.getItemPic(value.id);
         if(icon)
         {
            iconGrid = new MGrid_background();
            iconGrid.x = 170;
            iconGrid.y = bgHeight + 10;
            iconGrid.addChild(icon);
            icon.x = iconGrid.width - icon.height >> 1;
            icon.y = iconGrid.height - icon.height >> 1;
            background.addChild(iconGrid);
         }
         content1TF = new TextField();
         content1TF.setTextFormat(leadingFormat);
         content1TF.defaultTextFormat = leadingFormat;
         content1TF.textColor = 16777215;
         content1TF.multiline = true;
         content1TF.multiline = true;
         content1TF.wordWrap = true;
         content1TF.htmlText = "<font face=\'" + LangUtil.get("COMMON_FONT") + "\' size=\'12\'>" + value.baseInfo + "</font>";
         content1TF.width = MAX_WIDTH;
         content1TF.x = PADDING;
         content1TF.y = bgHeight + 5;
         content1TF.autoSize = TextFieldAutoSize.LEFT;
         bgHeight += 5 + content1TF.height;
         background.addChild(content1TF);
         if(Boolean(value.desc) && value.desc != "")
         {
            if(String(value.desc).substr(0,5) == "<br/>")
            {
               value.desc = value.desc.substr(5);
            }
            format2 = new TextFormat();
            format2.leading = 4;
            content2TF = new TextField();
            content2TF.setTextFormat(leadingFormat);
            content2TF.defaultTextFormat = leadingFormat;
            content2TF.textColor = 16777215;
            content2TF.multiline = true;
            content2TF.wordWrap = true;
            content2TF.htmlText = "<font face=\'" + LangUtil.get("COMMON_FONT") + "\' size=\'12\'>" + value.desc + "</font>";
            content2TF.width = MAX_WIDTH;
            content2TF.x = PADDING;
            content2TF.y = bgHeight + 5;
            content2TF.autoSize = TextFieldAutoSize.LEFT;
            bgHeight += 5 + content2TF.height;
            background.addChild(content2TF);
         }
         line = new LineHPicF();
         line.width = MAX_WIDTH;
         line.x = PADDING;
         line.y = bgHeight + 5;
         bgHeight += 5 + line.height;
         background.addChild(line);
         if(category == ItemType.BaoShi && !ItemFactory.isItemAHuiZhangShi(value.id))
         {
            contentBaoShiTF = new TextField();
            contentBaoShiTF.setTextFormat(formatCenter);
            contentBaoShiTF.defaultTextFormat = formatCenter;
            contentBaoShiTF.width = MAX_WIDTH;
            contentBaoShiTF.multiline = true;
            contentBaoShiTF.wordWrap = true;
            contentBaoShiTF.x = PADDING;
            contentBaoShiTF.y = bgHeight + 5;
            contentBaoShiTF.textColor = 16777215;
            if(ItemFactory.isItemAGouYu(value.id))
            {
               contentBaoShiTF.htmlText = "<font face=\'" + LangUtil.get("COMMON_FONT") + "\' size=\'12\'>" + LangUtil.get("MTOOTIP_STONE_GOUYU_PRORERTIES") + value.attributeDesc + "</font>";
            }
            else
            {
               contentBaoShiTF.htmlText = "<font face=\'" + LangUtil.get("COMMON_FONT") + "\' size=\'12\'>" + CN.MTOOTIP_STONE_PRORERTIES + value.attributeDesc + "</font>";
            }
            contentBaoShiTF.autoSize = TextFieldAutoSize.CENTER;
            bgHeight += 5 + contentBaoShiTF.height;
            background.addChild(contentBaoShiTF);
         }
         content4Text = "";
         if(API && API.ui && Boolean(API.ui.content) && Boolean(API.ui.content.shopWindow) && Boolean(API.ui.content.contains(API.ui.content.shopWindow)))
         {
            priceText = "";
            if(!value.isBuyPrice)
            {
               value.count = value.count <= 0 ? 1 : value.count;
               totalPrice = Math.floor(value.price * value.count / 3);
               if(totalPrice == 0 && value.price > 0)
               {
                  totalPrice = 1;
               }
               priceText = CN.MTOOTIP_SALE_TOTAL_PRICE + totalPrice;
            }
            else
            {
               priceText = CN.MTOOTIP_BUY_TOTAL_PRICE + value.price;
            }
            content4Text += setTextColor(priceText,65280) + "<br/>";
         }
         if(Boolean(value.hasOwnProperty("isShowCanTrade")) && value.isShowCanTrade != -1)
         {
            content4Text += setTextColor(value.canTrade ? CN.MTOOTIP_NOT_CANTRADE : CN.MTOOTIP_CANTRADE,9349336);
         }
         content4TF = new TextField();
         content4TF.setTextFormat(formatCenter);
         content4TF.defaultTextFormat = formatCenter;
         content4TF.width = MAX_WIDTH;
         content4TF.multiline = true;
         content4TF.x = PADDING;
         content4TF.y = bgHeight + 5;
         content4TF.htmlText = content4Text;
         content4TF.autoSize = TextFieldAutoSize.CENTER;
         bgHeight += 5 + content4TF.height;
         background.addChild(content4TF);
         content5Text = "";
         if(value.expiration > 0)
         {
            tick = function(param1:TimerEvent):void
            {
               var _loc3_:int = int(timeOutTime - 1);
               timeOutTime = _loc3_;
               content5TF.htmlText = content5Text + setTextColor(BaseUtil.getTimeOutTime(timeOutTime),65280);
               if(timeOutTime <= 0)
               {
                  tickComplete(null);
               }
            };
            tickComplete = function(param1:TimerEvent):void
            {
               if(time)
               {
                  time.removeEventListener(TimerEvent.TIMER,tick);
                  time.removeEventListener(TimerEvent.TIMER_COMPLETE,tickComplete);
                  time.stop();
                  time = null;
               }
               var _loc2_:uint = uint(Number(value.expiration) * 1000 <= new Date().getTime() ? 16711680 : 65280);
               content5Text += setTextColor(BaseUtil.getCNDateString(value.expiration),16711680);
               content5TF.htmlText = content5Text;
            };
            content5TF = new TextField();
            content5TF.setTextFormat(formatCenter);
            content5TF.defaultTextFormat = formatCenter;
            content5TF.width = MAX_WIDTH;
            content5TF.height = 20;
            content5TF.x = PADDING;
            content5TF.y = bgHeight + 5;
            content5TF.textColor = 16711680;
            content5TF.autoSize = TextFieldAutoSize.CENTER;
            content5Text += setTextColor("<br/>" + CN.MTOOTIP_EXPIRATION,9349336);
            timeOutTime = BaseUtil.getLeftTime(value.expiration);
            if(timeOutTime > 0)
            {
               content5TF.htmlText = content5Text + setTextColor(BaseUtil.getTimeOutTime(timeOutTime),65280);
               time = new Timer(1000,timeOutTime);
               time.addEventListener(TimerEvent.TIMER,tick);
               time.addEventListener(TimerEvent.TIMER_COMPLETE,tickComplete);
               time.start();
            }
            else
            {
               colorExpiration = uint(Number(value.expiration) * 1000 <= new Date().getTime() ? 16711680 : 65280);
               content5Text += setTextColor(BaseUtil.getCNDateString(value.expiration),16711680);
               content5TF.htmlText = content5Text;
            }
            bgHeight += 5 + content5TF.height;
            background.addChild(content5TF);
         }
         background.width = MAX_WIDTH + PADDING * 2 - 3;
         background.height = bgHeight + PADDING;
         return background;
      }
   }
}

