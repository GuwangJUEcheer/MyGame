package com.mxw.uifl.base.controls.tips
{
   import com.mxw.common.gameCommon.language.CN;
   import com.mxw.common.tools.LangUtil;
   import com.mxw.common.tools.PicTool;
   import com.mxw.data.attribute.HolyAttrType;
   import com.mxw.uifl.base.utils.BaseUtil;
   import flash.display.MovieClip;
   import flash.display.Sprite;
   import flash.events.TimerEvent;
   import flash.text.TextField;
   import flash.text.TextFieldAutoSize;
   import flash.text.TextFormat;
   import flash.text.TextFormatAlign;
   import flash.utils.Timer;
   
   public class MToolTipShenQiTip extends MToolTipItem
   {
      
      public function MToolTipShenQiTip()
      {
         super();
      }
      
      public static function createShenQiTip(param1:Object, param2:Object = null) : Sprite
      {
         var _loc4_:Sprite = null;
         var _loc3_:Sprite = new Sprite();
         if(param1)
         {
            _loc4_ = createShenqiTipSprite(param1);
            _loc3_.addChild(_loc4_);
         }
         var _loc5_:int = _loc4_.width;
         var _loc6_:int = _loc4_.height;
         _loc3_.graphics.beginFill(0,0);
         _loc3_.graphics.drawRect(0,0,_loc5_,_loc6_);
         _loc3_.graphics.endFill();
         return _loc3_;
      }
      
      public static function createShenqiTipSprite(param1:Object) : Sprite
      {
         var content4TF:TextField;
         var content4Text:String;
         var formatCenter:TextFormat;
         var contentText3:String;
         var titleTF:TextField;
         var content3TF:TextField;
         var background:Sprite = null;
         var bgHeight:int = 0;
         var titleFormat:TextFormat = null;
         var content1TF:TextField = null;
         var icon:MovieClip = null;
         var iconEffect:MovieClip = null;
         var line:Sprite = null;
         var content5Text:String = null;
         var iconGrid:Sprite = null;
         var content2TF:TextField = null;
         var baseAttrText:String = null;
         var baseIndex:int = 0;
         var base:Object = null;
         var plusAttrText:String = null;
         var plus:Object = null;
         var content5TF:TextField = null;
         var countDown:String = null;
         var timeOutTime:int = 0;
         var tick:Function = null;
         var tickComplete:Function = null;
         var time:Timer = null;
         var colorExpiration:uint = 0;
         var value:Object = param1;
         background = new ToolTip_background();
         bgHeight = PADDING;
         var leadingFormat:TextFormat = new TextFormat();
         leadingFormat.leading = 4;
         titleFormat = new TextFormat();
         titleFormat.align = TextFormatAlign.CENTER;
         titleFormat.color = 16733336;
         titleFormat.size = 14;
         titleFormat.bold = true;
         titleTF = new TextField();
         titleTF.width = MAX_WIDTH;
         titleTF.height = 20;
         titleTF.x = PADDING;
         titleTF.y = bgHeight;
         titleTF.setTextFormat(titleFormat);
         titleTF.defaultTextFormat = titleFormat;
         titleTF.htmlText = "<font face=\'" + LangUtil.get("COMMON_FONT") + "\' size=\'14\'>" + (value.name ? value.name : "") + "</font>";
         bgHeight += titleTF.height;
         background.addChild(titleTF);
         content1TF = new TextField();
         content1TF.setTextFormat(leadingFormat);
         content1TF.defaultTextFormat = leadingFormat;
         content1TF.textColor = 16777215;
         content1TF.multiline = true;
         content1TF.wordWrap = true;
         content1TF.htmlText = "<font face=\'" + LangUtil.get("COMMON_FONT") + "\' size=\'12\'>" + value.baseInfo + "</font>";
         content1TF.width = MAX_WIDTH;
         content1TF.x = PADDING;
         content1TF.y = bgHeight + 5;
         content1TF.autoSize = TextFieldAutoSize.LEFT;
         bgHeight += 5 + content1TF.height;
         background.addChild(content1TF);
         icon = PicTool.getItemPic(value.id,PicTool.ICON_ADVANCE);
         if(icon)
         {
            iconGrid = new EquipAptitudePinkF();
            iconGrid.x = 170;
            iconGrid.y = content1TF.y + (content1TF.height - iconGrid.height >> 1);
            iconGrid.addChild(icon);
            icon.x = iconGrid.width - icon.height >> 1;
            icon.y = iconGrid.height - icon.height >> 1;
            background.addChild(iconGrid);
            iconEffect = new EquipAnimationF();
            iconEffect.x = iconEffect.y = 1;
            iconEffect.mouseChildren = iconEffect.mouseEnabled = false;
            icon.addChild(iconEffect);
         }
         if(Boolean(value.desc) && value.desc != "")
         {
            if(String(value.desc).substr(0,5) == "<br/>")
            {
               value.desc = value.desc.substr(5);
            }
            content2TF = new TextField();
            content2TF.setTextFormat(leadingFormat);
            content2TF.defaultTextFormat = leadingFormat;
            content2TF.textColor = 16777215;
            content2TF.multiline = true;
            content2TF.wordWrap = true;
            content2TF.htmlText = "<font face=\'" + LangUtil.get("COMMON_FONT") + "\' size=\'12\'>" + value.desc + "</font>";
            content2TF.width = MAX_WIDTH;
            content2TF.x = PADDING;
            content2TF.y = bgHeight;
            content2TF.autoSize = TextFieldAutoSize.LEFT;
            bgHeight += content2TF.height;
            background.addChild(content2TF);
         }
         line = new LineHPicF();
         line.width = MAX_WIDTH;
         line.x = PADDING;
         line.y = bgHeight + 5;
         bgHeight += 5 + line.height;
         background.addChild(line);
         contentText3 = "";
         contentText3 += setTextColor(CN.MTOOTIP_BASS_ARRT + "<br/> ",16751126);
         if(value.baseAttrList.length > 0)
         {
            baseAttrText = "";
            baseIndex = 0;
            for each(base in value.baseAttrList)
            {
               if(baseIndex == value.baseAttrList.length - 1)
               {
                  baseAttrText += getBaseAttrName(base.subAttrType) + "　+" + base.subArrtValue;
               }
               else
               {
                  baseAttrText += getBaseAttrName(base.subAttrType) + "　+" + base.subArrtValue + "<br/> ";
               }
               baseIndex++;
            }
            contentText3 += setTextColor(baseAttrText,16733336);
         }
         if(Boolean(value.plusAttrList) && value.plusAttrList.length > 0)
         {
            contentText3 += setTextColor("<br/>" + CN.MTOOTIP_SPECIAL_ARRT + "<br/>",16751126);
            plusAttrText = "";
            for each(plus in value.plusAttrList)
            {
               switch(plus.type)
               {
                  case HolyAttrType.BRING_HP:
                     plusAttrText += CN.replaceString(LangUtil.get("SHENQI_PLUS_BRING_HP"),plus.value) + "\r";
                     break;
                  case HolyAttrType.SEAL_PET:
                     plusAttrText += CN.replaceString(LangUtil.get("SHENQI_PLUS_SEAL_PET"),plus.value) + "\r";
                     break;
                  case HolyAttrType.TRIPLE_BSK:
                     plusAttrText += CN.replaceString(LangUtil.get("SHENQI_PLUS_TRIPLE_BSK"),plus.value) + "\r";
               }
            }
            contentText3 += setTextColor(plusAttrText,16777215);
         }
         content3TF = new TextField();
         content3TF.setTextFormat(leadingFormat);
         content3TF.defaultTextFormat = leadingFormat;
         content3TF.multiline = true;
         content3TF.wordWrap = true;
         content3TF.htmlText = "<font face=\'" + LangUtil.get("COMMON_FONT") + "\' size=\'12\'>" + contentText3 + "</font>";
         content3TF.width = MAX_WIDTH;
         content3TF.x = PADDING;
         content3TF.y = bgHeight + 5;
         content3TF.autoSize = TextFieldAutoSize.LEFT;
         bgHeight += 5 + content3TF.height;
         background.addChild(content3TF);
         formatCenter = new TextFormat();
         formatCenter.align = TextFormatAlign.CENTER;
         formatCenter.leading = 4;
         content4Text = "";
         content4Text += setTextColor(value.canTrade ? CN.MTOOTIP_NOT_CANTRADE : CN.MTOOTIP_CANTRADE,9349336);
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

