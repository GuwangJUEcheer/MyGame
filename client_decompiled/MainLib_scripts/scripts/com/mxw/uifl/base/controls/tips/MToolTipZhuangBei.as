package com.mxw.uifl.base.controls.tips
{
   import com.mxw.common.API;
   import com.mxw.common.ImgUtil;
   import com.mxw.common.data.items.EqpData;
   import com.mxw.common.data.items.ItemFactory;
   import com.mxw.common.gameCommon.config.SysCfg;
   import com.mxw.common.gameCommon.display.ByteArrayImage;
   import com.mxw.common.gameCommon.language.CN;
   import com.mxw.common.gameCommon.utils.ObjectAccessor;
   import com.mxw.common.tools.ImgType;
   import com.mxw.common.tools.ItemType;
   import com.mxw.common.tools.LangUtil;
   import com.mxw.common.tools.PicTool;
   import com.mxw.common.tools.StringTool;
   import com.mxw.common.ui.Style;
   import com.mxw.data.attribute.SubAttrType;
   import com.mxw.data.enums.EquipmentPosition;
   import com.mxw.uifl.base.controls.GradientTextField;
   import com.mxw.uifl.base.utils.BaseLoading;
   import com.mxw.uifl.base.utils.BaseUtil;
   import com.mxw.uifl.utils.EquipAptitudeUtil;
   import flash.display.MovieClip;
   import flash.display.Shape;
   import flash.display.Sprite;
   import flash.events.Event;
   import flash.events.TimerEvent;
   import flash.geom.Point;
   import flash.text.TextField;
   import flash.text.TextFieldAutoSize;
   import flash.text.TextFormat;
   import flash.text.TextFormatAlign;
   import flash.utils.Timer;
   
   public class MToolTipZhuangBei extends MToolTipItem
   {
      
      public function MToolTipZhuangBei()
      {
         super();
      }
      
      private static function createEqpTipSprite(param1:Object, param2:Boolean = false) : Sprite
      {
         var content6TF:TextField;
         var content5Text:String;
         var formatCenter:TextFormat;
         var content5TF:TextField;
         var formatCenter5:TextFormat;
         var content4TF:TextField;
         var leadingFormat:TextFormat;
         var content4Text:String;
         var content6Text:String;
         var contentText3:String;
         var line2:Sprite;
         var naijiudu:String;
         var content3TF:TextField;
         var line:Sprite;
         var mobExpProps:Array;
         var mobExpText:String;
         var reforgeTF:TextField;
         var reforgeFormat:TextFormat;
         var reforgeDate:Date;
         var _m:int;
         var _d:int;
         var _h:int;
         var _min:int;
         var _s:int;
         var ms:String;
         var ds:String;
         var hs:String;
         var mins:String;
         var secs:String;
         var timeStr:String;
         var _plusLineYulian:String;
         var _plusLineA:String;
         var _plusLineB:String;
         var _plusLineC:String;
         var _plusLineD:String;
         var _plusLineE:String;
         var _plusLineF:String;
         var _plusOverlay:Sprite;
         var _mythOverlay:Sprite;
         var specialIndex:int;
         var isTransformCard:Boolean;
         var _locPrefixHistory:Array;
         var _locExcellent:int;
         var _locPerfect:int;
         var _locEntry:int;
         var compareSuffixTF:TextField;
         var titleGroupWidth:Number;
         var leftSeconds:int;
         var leftDays:int;
         var leftHours:int;
         var leftMinutes:int;
         var leftSecs:int;
         var aptitudeIcon:Sprite = null;
         var equipAnimationF:MovieClip = null;
         var background:Sprite = null;
         var bgHeight:int = 0;
         var titleTF:TextField = null;
         var titleGradientTF:GradientTextField = null;
         var content1TF:TextField = null;
         var icon:MovieClip = null;
         var content7Text:String = null;
         var keyinComplete:Function = null;
         var iconGrid:Sprite = null;
         var broken:Sprite = null;
         var content2TF:TextField = null;
         var strengthColor:uint = 0;
         var strengthText:String = null;
         var bl:Boolean = false;
         var starSprite:Sprite = null;
         var plusAttrText_yulian:String = null;
         var plusAttrGradientEntries:Array = [];
         var plusAttrStartLine:int = -1;
         var mythGradientEntries:Array = [];
         var mythGradientStartLine:int = -1;
         var mythStarLineIndex:int = -1;
         var mythTitleColor:uint = 0;
         var plus:Object = null;
         var bai:int = 0;
         var plusAttrText:String = null;
         var valueTo:Object = null;
         var teShuProps:Array = null;
         var plus0:Object = null;
         var forgeAdditiveRatioTitle:String = null;
         var forgeAdditiveRatio:int = 0;
         var matched:Boolean = false;
         var plusValueText:String = null;
         var equ:Object = null;
         var chuanshuo:String = null;
         var specialText:String = null;
         var special:Object = null;
         var tempStrengthTF:TextField = null;
         var blueDiamond:Sprite = null;
         var blueDiamond1:Sprite = null;
         var addStrength:TextField = null;
         var inlaySprite:Sprite = null;
         var tempInlayTF:TextField = null;
         var goldDiamond:Sprite = null;
         var mythStarLabelTF:TextField = null;
         var mythStarSprite:Sprite = null;
         var _locLineY:Number = 0;
         var _locLine:int = 0;
         var colorCrashTime:uint = 0;
         var priceText:String = null;
         var totalPrice:int = 0;
         var content7TF:TextField = null;
         var countDown:String = null;
         var timeOutTime:int = 0;
         var tick:Function = null;
         var tickComplete:Function = null;
         var time:Timer = null;
         var keyinStr:String = null;
         var keyinPercent:Number = Number(NaN);
         var objCarve:Object = null;
         var iconKeyin:MovieClip = null;
         var iconKeyinCopy:MovieClip = null;
         var uibmpObject:Object = null;
         var _value:Object = null;
         var _mask:Shape = null;
         var value:Object = param1;
         keyinComplete = function(param1:Event):void
         {
            BaseLoading.hideLoading(background);
         };
         background = new ToolTip_background();
         bgHeight = PADDING;
         var titleFormat:TextFormat = new TextFormat();
         var compareSuffixHtml:String = value.hasOwnProperty("compareSuffixHtml") ? value.compareSuffixHtml : "";
         var titleName:String = value.name ? value.name : "";
         if(value.hasOwnProperty("mythForgeType"))
         {
            _locPrefixHistory = decodeMythForgeHistory(int(value.mythForgeType));
            _locExcellent = 0;
            _locPerfect = 0;
            for each(_locEntry in _locPrefixHistory)
            {
               if(_locEntry >= 2)
               {
                  _locExcellent++;
               }
               if(_locEntry >= 3)
               {
                  _locPerfect++;
               }
            }
            if(_locPerfect >= 3)
            {
               titleName = "创世の" + titleName;
            }
            else if(_locExcellent >= 3)
            {
               titleName = "御灵の" + titleName;
            }
            else if(_locPrefixHistory.length >= 5)
            {
               titleName = "尘世の" + titleName;
            }
         }
         compareSuffixTF = null;
         titleGroupWidth = 0;
         titleFormat.align = TextFormatAlign.CENTER;
         titleFormat.color = EqpData.APTITUDE_COLORS[EquipAptitudeUtil.getDisplayAptitude(value)];
         titleFormat.size = 14;
         titleFormat.bold = true;
         titleFormat.font = LangUtil.get("COMMON_FONT");
         titleTF = new TextField();
         titleTF.width = MAX_WIDTH;
         titleTF.height = 20;
         titleTF.x = PADDING;
         titleTF.y = bgHeight;
         titleTF.setTextFormat(titleFormat);
         titleTF.defaultTextFormat = titleFormat;
         titleTF.htmlText = "<font face=\'" + LangUtil.get("COMMON_FONT") + "\' size=\'14\'>" + titleName + "</font>" + compareSuffixHtml;
         background.addChild(titleTF);
         if(ItemFactory.isMythRainbowItem(value))
         {
            titleTF.visible = false;
            titleGradientTF = new GradientTextField(0,titleFormat);
            titleGradientTF.colors = ItemFactory.ZB_LINGHUA_TRUE_COLORS;
            titleGradientTF.alphas = ItemFactory.ZB_LINGHUA_TRUE_ALPHAS;
            titleGradientTF.ratios = ItemFactory.ZB_LINGHUA_TRUE_RATIOS;
            titleGradientTF.text = titleName;
            titleGradientTF.y = bgHeight;
            if(compareSuffixHtml != "")
            {
               compareSuffixTF = new TextField();
               compareSuffixTF.autoSize = TextFieldAutoSize.LEFT;
               compareSuffixTF.multiline = false;
               compareSuffixTF.selectable = false;
               compareSuffixTF.filters = BaseUtil.getGlowFilter();
               compareSuffixTF.defaultTextFormat = titleFormat;
               compareSuffixTF.htmlText = "<font face=\'" + LangUtil.get("COMMON_FONT") + "\' size=\'14\'>" + compareSuffixHtml + "</font>";
               titleGroupWidth = titleGradientTF.width + compareSuffixTF.width;
               titleGradientTF.x = PADDING + (MAX_WIDTH - titleGroupWidth) / 2;
               compareSuffixTF.x = titleGradientTF.x + titleGradientTF.width;
               compareSuffixTF.y = bgHeight + 1;
               background.addChild(compareSuffixTF);
            }
            else
            {
               titleGradientTF.x = PADDING + (MAX_WIDTH - titleGradientTF.width) / 2;
            }
            background.addChild(titleGradientTF);
         }
         bgHeight += titleTF.height;
         if(int(value.id / 10000) == 121 && value.reforgeTime > 0)
         {
            reforgeTF = new TextField();
            reforgeTF.width = MAX_WIDTH;
            reforgeTF.height = 20;
            reforgeTF.x = PADDING;
            reforgeTF.y = bgHeight;
            reforgeFormat = new TextFormat();
            reforgeFormat.align = TextFormatAlign.CENTER;
            reforgeFormat.color = 65280;
            reforgeFormat.size = 12;
            reforgeTF.defaultTextFormat = reforgeFormat;
            reforgeDate = new Date(value.reforgeTime * 1000);
            _m = reforgeDate.month + 1;
            _d = reforgeDate.date;
            _h = reforgeDate.hours;
            _min = reforgeDate.minutes;
            _s = reforgeDate.seconds;
            ms = _m < 10 ? "0" + _m : "" + _m;
            ds = _d < 10 ? "0" + _d : "" + _d;
            hs = _h < 10 ? "0" + _h : "" + _h;
            mins = _min < 10 ? "0" + _min : "" + _min;
            secs = _s < 10 ? "0" + _s : "" + _s;
            timeStr = reforgeDate.fullYear + "-" + ms + "-" + ds + " " + hs + ":" + mins + ":" + secs;
            reforgeTF.text = "该卡片已重铸属性 时间：" + timeStr;
            reforgeTF.multiline = true;
            reforgeTF.wordWrap = true;
            bgHeight += reforgeTF.height;
            background.addChild(reforgeTF);
         }
         leadingFormat = new TextFormat();
         leadingFormat.leading = 4;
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
         icon = PicTool.getItemPic(value.id);
         if(icon)
         {
            iconGrid = new MGrid_background();
            iconGrid.x = 170;
            iconGrid.y = content1TF.y + (content1TF.height - iconGrid.height >> 1);
            iconGrid.addChild(icon);
            icon.x = iconGrid.width - icon.height >> 1;
            icon.y = iconGrid.height - icon.height >> 1;
            if(value.hasOwnProperty("aptitude"))
            {
               aptitudeIcon = EquipAptitudeUtil.createAptitudeIconByItem(value);
               if(aptitudeIcon)
               {
                  aptitudeIcon.x = aptitudeIcon.y = -3;
                  aptitudeIcon.mouseChildren = aptitudeIcon.mouseEnabled = false;
                  icon.addChild(aptitudeIcon);
               }
               equipAnimationF = EquipAptitudeUtil.createEquipAnimationByItem(value);
               if(equipAnimationF)
               {
                  equipAnimationF.x = equipAnimationF.y = 1;
                  equipAnimationF.mouseChildren = equipAnimationF.mouseEnabled = false;
                  icon.addChild(equipAnimationF);
               }
            }
            if(value.crashTime > 0)
            {
               broken = BaseUtil.getImageText(CN.PET_EQPBROKENF) as Sprite;
               iconGrid.addChild(broken);
            }
            background.addChild(iconGrid);
         }
         if(Boolean(value.desc) && value.desc != "")
         {
            if(value.desc.substr(0,5) == "<br/>")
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
         naijiudu = (value.endure && value.maxEndure) == -1 ? CN.MTOOTIP_MAX_ENDURE : value.endure + "/" + value.maxEndure;
         contentText3 += setTextColor(CN.MTOOTIP_ENDURE + naijiudu,16777215);
         if(ItemFactory.isItemAYuLian(value.id))
         {
            contentText3 += "<br/>" + setTextColor(value.gouyu_count,12553148);
         }
         else if(ItemFactory.isItemAHuiZhang(value.id) || ItemType.isItemAShiZhuang(value.id) || ItemType.isItemAPetShiZhuang(value.id))
         {
            contentText3 += "";
         }
         else
         {
            strengthColor = uint(value.strengthLevel == 0 ? 16777215 : 16751126);
            if(value.strengthInfo)
            {
               strengthText = "<br/>" + CN.MTOOTIP_STRENGH_LEVEL + value.strengthInfo.length;
               if(value.strengthInfo.length > 0 && ItemFactory.getStrengthState(value.strengthLevel))
               {
                  strengthText += CN.MTOOTIP_MANXING;
               }
               contentText3 += setTextColor(strengthText,strengthColor);
               if(value.strengthInfo.length > 0)
               {
                  bl = value.strengthLevel > 10 ? true : false;
                  contentText3 += "<br/>";
                  starSprite = createStarSprite(value.strengthLevel,bl);
                  starSprite.x = 22;
                  starSprite.y = bgHeight + 38;
                  background.addChild(starSprite);
               }
            }
         }
         if(ItemFactory.isItemAYuLian(value.id) || ItemFactory.isItemAHuiZhang(value.id))
         {
            contentText3 += setTextColor("<br/>" + CN.MTOOTIP_BASS_ARRT,16751126);
            if(Boolean(value.plusAttrList) && value.plusAttrList.length > 0)
            {
               if(ItemFactory.isMythRainbowItem(value))
               {
                  plusAttrStartLine = getHtmlLineCount(contentText3);
               }
               plusAttrText_yulian = "";
               for each(plus in value.plusAttrList)
               {
                  _plusLineYulian = "　" + getBaseAttrName(plus.subAttrType) + "　+" + plus.subArrtValue;
                  plusAttrText_yulian += "<br/>" + _plusLineYulian;
                  if(ItemFactory.isMythRainbowItem(value))
                  {
                     plusAttrGradientEntries.push(_plusLineYulian);
                  }
               }
               contentText3 += setTextColor(plusAttrText_yulian,EqpData.APTITUDE_COLORS[value.aptitude]);
            }
         }
         else
         {
            if(value.bornAttrValue > 0 && value.baseAttrValue > 0 && value.bornAttrValue == value.baseAttrValue)
            {
               contentText3 += setTextColor("<br/>" + CN.MTOOTIP_BASS_ARRT + CN.MTOOTIP_MANTIANSHENG + "<br/>",16751126);
            }
            else if(value.bornAttrValue > 0 && value.baseAttrValue > 0)
            {
               bai = Math.round(value.bornAttrValue * 100 / value.baseAttrValue);
               if(bai == 100)
               {
                  bai = 99;
               }
               contentText3 += setTextColor("<br/>" + CN.MTOOTIP_BASS_ARRT + "（" + CN.MTOOTIP_TIANSHENG + bai + "%  +" + value.bornAttrValue + "）" + "<br/>",16751126);
            }
            else if(value.baseAttrValue > 0)
            {
               contentText3 += setTextColor("<br/>" + CN.MTOOTIP_BASS_ARRT + "<br/>",16751126);
            }
            if(value.baseAttrType != -1 && value.baseAttrType != SubAttrType.MONEY && value.baseAttrValue > 0)
            {
               contentText3 += setTextColor("　" + getBaseAttrName(value.baseAttrType) + "　+" + value.baseAttrValue,16777215);
            }
            if(value.bornAttrValue > 0)
            {
               contentText3 += setTextColor(CN.MTOOTIP_INNATENESS + value.bornAttrValue,16751126);
            }
            if(value.strengthValue > 0)
            {
               contentText3 += setTextColor(CN.MTOOTIP_STRENGH + value.strengthValue,4059383);
            }
            if(Boolean(value.plusAttrList) && value.plusAttrList.length > 0)
            {
               if(value.hasOwnProperty("forgeAdditiveRatio") && value.forgeAdditiveRatio > 0)
               {
                  forgeAdditiveRatioTitle = CN.replaceString(LangUtil.get("MTOOTIP_ITEM_QIANCHUI_BAILIAN"),value.forgeAdditiveRatio,RATIO);
                  contentText3 += setTextColor("<br/>" + CN.MTOOTIP_PLUS_ARRT + "   " + forgeAdditiveRatioTitle,16751126);
                  if(ItemFactory.isMythRainbowItem(value))
                  {
                     plusAttrStartLine = getHtmlLineCount(contentText3);
                  }
               }
               else
               {
                  contentText3 += setTextColor("<br/>" + CN.MTOOTIP_PLUS_ARRT,16751126);
                  if(ItemFactory.isMythRainbowItem(value))
                  {
                     plusAttrStartLine = getHtmlLineCount(contentText3);
                  }
               }
               plusAttrText = "";
               valueTo = StringTool.getPlusPositionConfig(value.stage,value.equipTypeStr);
               teShuProps = new Array();
               mobExpProps = new Array();
               for each(plus0 in value.plusAttrList)
               {
                  if(plus0.subAttrType == SubAttrType.ANTI_SEAL_PET)
                  {
                     teShuProps.push(plus0);
                  }
                  else if(plus0.subAttrType == SubAttrType.MOB_EXP)
                  {
                     mobExpProps.push(plus0);
                  }
                  else
                  {
                     forgeAdditiveRatio = 0;
                     plusValueText = plus0.subArrtValue + (plus0.subAttrType == SubAttrType.ATK_RATE || plus0.subAttrType == SubAttrType.DAMAGE_REFLECT || plus0.subAttrType == SubAttrType.DAMAGE_REDUCE || plus0.subAttrType == SubAttrType.IGNORE_DEF ? "%" : "");
                     if(value.hasOwnProperty("forgeAdditiveRatio") && value.forgeAdditiveRatio > 0)
                     {
                        forgeAdditiveRatio = Math.ceil(plus0.subArrtValue * value.forgeAdditiveRatio * RATIO / 100);
                     }
                     if(valueTo)
                     {
                        matched = false;
                        for each(equ in valueTo)
                        {
                           if(equ.type == getBaseAttrStr(plus0.subAttrType))
                           {
                              matched = true;
                              if(equ.valueTo == plus0.subArrtValue)
                              {
                                 if(forgeAdditiveRatio > 0)
                                 {
                                    _plusLineA = "　" + getBaseAttrName(plus0.subAttrType) + "　+" + plusValueText;
                                    plusAttrText += "<br/>" + _plusLineA + "  " + CN.replaceString(LangUtil.get("MTOOTIP_ITEM_ZHUI"),forgeAdditiveRatio) + LangUtil.get("MTOOTIP_MANMENGHUAN_ZHI");
                                    if(ItemFactory.isMythRainbowItem(value))
                                    {
                                       plusAttrGradientEntries.push(_plusLineA);
                                    }
                                 }
                                 else
                                 {
                                    _plusLineB = "　" + getBaseAttrName(plus0.subAttrType) + "　+" + plusValueText;
                                    plusAttrText += "<br/>" + _plusLineB + LangUtil.get("MTOOTIP_MANMENGHUAN_ZHI");
                                    if(ItemFactory.isMythRainbowItem(value))
                                    {
                                       plusAttrGradientEntries.push(_plusLineB);
                                    }
                                 }
                              }
                              else if(forgeAdditiveRatio > 0)
                              {
                                 _plusLineC = "　" + getBaseAttrName(plus0.subAttrType) + "　+" + plusValueText;
                                 plusAttrText += "<br/>" + _plusLineC + "  " + CN.replaceString(LangUtil.get("MTOOTIP_ITEM_ZHUI"),forgeAdditiveRatio) + CN.replaceString(LangUtil.get("MTOOTIP_ZUIDA_KETISHENG_DEMENGHUANZHI"),equ.valueTo);
                                 if(ItemFactory.isMythRainbowItem(value))
                                 {
                                    plusAttrGradientEntries.push(_plusLineC);
                                 }
                              }
                              else
                              {
                                 _plusLineD = "　" + getBaseAttrName(plus0.subAttrType) + "　+" + plusValueText;
                                 plusAttrText += "<br/>" + _plusLineD + CN.replaceString(LangUtil.get("MTOOTIP_ZUIDA_KETISHENG_DEMENGHUANZHI"),equ.valueTo);
                                 if(ItemFactory.isMythRainbowItem(value))
                                 {
                                    plusAttrGradientEntries.push(_plusLineD);
                                 }
                              }
                           }
                        }
                        if(!matched)
                        {
                           _plusLineF = "　" + getBaseAttrName(plus0.subAttrType) + "　+" + plusValueText;
                           plusAttrText += "<br/>" + _plusLineF;
                           if(ItemFactory.isMythRainbowItem(value))
                           {
                              plusAttrGradientEntries.push(_plusLineF);
                           }
                        }
                     }
                     else if(forgeAdditiveRatio > 0)
                     {
                        _plusLineE = "　" + getBaseAttrName(plus0.subAttrType) + "　+" + plusValueText;
                        plusAttrText += "<br/>" + _plusLineE + "  " + CN.replaceString(LangUtil.get("MTOOTIP_ITEM_ZHUI"),forgeAdditiveRatio);
                        if(ItemFactory.isMythRainbowItem(value))
                        {
                           plusAttrGradientEntries.push(_plusLineE);
                        }
                     }
                     else
                     {
                        _plusLineF = "　" + getBaseAttrName(plus0.subAttrType) + "　+" + plusValueText;
                        plusAttrText += "<br/>" + _plusLineF;
                        if(ItemFactory.isMythRainbowItem(value))
                        {
                           plusAttrGradientEntries.push(_plusLineF);
                        }
                     }
                  }
               }
               contentText3 += setTextColor(TipColumns.pack(plusAttrText),EqpData.APTITUDE_COLORS[value.aptitude]);
               if(mobExpProps.length > 0)
               {
                  mobExpText = "";
                  for each(plus in mobExpProps)
                  {
                     mobExpText += "<br/>　" + getBaseAttrName(plus.subAttrType) + "　+" + plus.subArrtValue + "%";
                  }
                  contentText3 += setTextColor(mobExpText,16738484);
               }
               if(teShuProps.length > 0)
               {
                  contentText3 += setTextColor("<br/>" + CN.MTOOTIP_SPECIAL_ARRT + "<br/>",16751126);
                  plusAttrText = "";
                  for each(plus in teShuProps)
                  {
                     switch(plus.subAttrType)
                     {
                        case SubAttrType.ANTI_SEAL_PET:
                           if(plusAttrText != "")
                           {
                              plusAttrText += "<br/>";
                           }
                           plusAttrText += CN.replaceString(LangUtil.get("ITEMFACTORY_ANQI_SEAL_PET"),plus.subArrtValue);
                     }
                  }
                  contentText3 += setTextColor(plusAttrText,16777215);
               }
            }
            if(value.hasOwnProperty("taleAttrValue") && value.taleAttrValue > 0)
            {
               contentText3 += setTextColor("<br/>" + LangUtil.get("MTOOTIP_ITEM_CHUANSHUO_SHUXING"),16751126);
               chuanshuo = "<br/>　" + getBaseAttrName(value.taleAttrType) + "　+" + value.taleAttrValue + (value.taleAttrType == SubAttrType.ATK_RATE || value.taleAttrType == SubAttrType.DAMAGE_REFLECT || value.taleAttrType == SubAttrType.DAMAGE_REDUCE || value.taleAttrType == SubAttrType.IGNORE_DEF ? "%" : "");
               contentText3 += setTextColor(chuanshuo,EqpData.APTITUDE_COLORS[value.aptitude]);
            }
            isTransformCard = int(value.itemId / 10000) == 121 || int(value.itemId / 10000) == 205;
            if((param2 || !SysCfg.getInstance().splitEquipExtraTooltip || isTransformCard) && (Boolean(value.specialAttrList) && value.specialAttrList.length > 0 || Boolean(value.specialEffectType) || Boolean(value.afterimageFlag)))
            {
               contentText3 += setTextColor("<br/>特性属性 ⚡",16751126);
               specialText = "";
               specialIndex = 0;
               for each(special in value.specialAttrList)
               {
                  specialText += "<br/>　" + getBaseAttrName(special.subAttrType) + "　+" + special.subArrtValue;
                  if((isTransformCard && specialIndex < 4 || !isTransformCard && specialIndex < 3) && special.subArrtValue > 0)
                  {
                     specialText += "%";
                  }
                  specialIndex++;
               }
               if(value.specialEffectType == 1)
               {
                  specialText += "<br/>　牛鬼の力：攻击时无论是否命中，回复自身2%血量";
               }
               else if(value.specialEffectType == 2)
               {
                  specialText += "<br/>　守鹤の力：攻击时2%概率获得特殊buff，提升10%防御，持续5秒";
               }
               else if(value.specialEffectType == 3)
               {
                  specialText += "<br/>　矶抚の力：攻击时2%概率获得特殊buff，提升10%攻击，持续5秒";
               }
               if(value.afterimageFlag > 0)
               {
                  specialText += "<br/>　残影显现!(特殊效果)";
               }
               contentText3 += setTextColor(specialText,EqpData.APTITUDE_COLORS[value.aptitude]);
            }
            if(!SysCfg.getInstance().splitEquipExtraTooltip && Boolean(value.mythAttrList) && value.mythAttrList.length > 0)
            {
               contentText3 += setTextColor("<br/>神话特殊属性 (" + int(value.mythForgeCount) + "/5)",16751126);
               mythTitleColor = uint(ItemFactory.isMythRainbowItem(value) ? 16751126 : getMythDisplayColor(value));
               if(ItemFactory.isMythRainbowItem(value))
               {
                  mythGradientStartLine = getHtmlLineCount(contentText3);
               }
               if(value.hasOwnProperty("mythForgeType"))
               {
                  mythStarLineIndex = getHtmlLineCount(contentText3);
                  specialText = "　神话星级：";
                  if(ItemFactory.isMythRainbowItem(value))
                  {
                     contentText3 += "<br/>" + specialText;
                  }
                  else
                  {
                     contentText3 += "<br/>" + setTextColor(specialText,mythTitleColor);
                  }
                  if(ItemFactory.isMythRainbowItem(value))
                  {
                     mythGradientEntries.push(specialText);
                  }
               }
               if(value.hasOwnProperty("mythSkillId") && int(value.mythSkillId) > 0)
               {
                  specialText = "　神话特技：" + getMythSkillName(int(value.mythSkillId)) + " Lv." + int(value.mythSkillLevel);
                  if(ItemFactory.isMythRainbowItem(value))
                  {
                     contentText3 += "<br/>" + specialText;
                     mythGradientEntries.push(specialText);
                  }
                  else
                  {
                     contentText3 += "<br/>" + setTextColor(specialText,mythTitleColor);
                  }
               }
               if(value.hasOwnProperty("mythWuxing") && int(value.mythWuxing) > 0)
               {
                  specialText = "　五行：" + getMythWuxingName(int(value.mythWuxing)) + " Lv." + int(value.mythWuxingLevel);
                  if(ItemFactory.isMythRainbowItem(value))
                  {
                     contentText3 += "<br/>" + specialText;
                     mythGradientEntries.push(specialText);
                  }
                  else
                  {
                     contentText3 += "<br/>" + setTextColor(specialText,mythTitleColor);
                  }
               }
               specialText = "";
               for each(special in value.mythAttrList)
               {
                  _plusLineF = "　" + getBaseAttrName(special.subAttrType) + "　+" + special.subArrtValue + "%";
                  specialText += "<br/>" + _plusLineF;
                  if(ItemFactory.isMythRainbowItem(value))
                  {
                     mythGradientEntries.push(_plusLineF);
                  }
               }
               if(ItemFactory.isMythRainbowItem(value))
               {
                  contentText3 += setTextColor(specialText,getMythDisplayColor(value));
               }
               else
               {
                  contentText3 += setTextColor(specialText,getMythDisplayColor(value));
               }
               if(value.hasOwnProperty("mythWuxing") && int(value.mythWuxing) > 0)
               {
                  contentText3 += "<br/>" + getMythActivationHint(value);
               }
            }
         }
         if(Boolean(value.inlayList) && value.inlayList.length > 0)
         {
            contentText3 += setTextColor("<br/>" + CN.MTOOTIP_INLAY_ARRT,16751126);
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
         if(!SysCfg.getInstance().splitEquipExtraTooltip && Boolean(value.mythAttrList) && value.mythAttrList.length > 0 && value.hasOwnProperty("mythForgeType"))
         {
            mythStarSprite = createMythStarSprite(int(value.mythForgeType),value.hasOwnProperty("mythForgeCount") ? int(value.mythForgeCount) : -1);
            mythStarSprite.x = PADDING + 72;
            mythStarSprite.y = content3TF.y + 1;
            mythStarLineIndex = getTextLineIndex(content3TF,"神话星级",mythStarLineIndex);
            if(mythStarLineIndex >= 0)
            {
               _locLineY = 0;
               _locLine = 0;
               while(_locLine < mythStarLineIndex && _locLine < content3TF.numLines)
               {
                  _locLineY += content3TF.getLineMetrics(_locLine).height;
                  _locLine++;
               }
               mythStarSprite.y += _locLineY;
            }
            background.addChild(mythStarSprite);
         }
         if(Boolean(value.strengthInfo) && value.strengthInfo.length > 0)
         {
            tempStrengthTF = new TextField();
            tempStrengthTF.autoSize = TextFieldAutoSize.LEFT;
            tempStrengthTF.htmlText = strengthText;
            blueDiamond = new BlueDiamondIconF();
            blueDiamond.x = PADDING + tempStrengthTF.width;
            blueDiamond.y = content3TF.y + 19 - 1;
            blueDiamond.filters = value.strengthLevel >= 10 ? null : Style.getDisableFilter();
            background.addChild(blueDiamond);
            if(value.strengthLevel > 10)
            {
               blueDiamond1 = new BlueDiamondIconF();
               blueDiamond1.x = blueDiamond.x + blueDiamond.width + 1;
               blueDiamond1.y = content3TF.y + 19 - 1;
               background.addChild(blueDiamond1);
               addStrength = new TextField();
               addStrength.autoSize = TextFieldAutoSize.LEFT;
               addStrength.filters = BaseUtil.getGlowFilter();
               addStrength.mouseEnabled = addStrength.selectable = false;
               addStrength.htmlText = LangUtil.get("MTOOTIP_ITEM_E_WAI_JIAYIXING");
               addStrength.x = blueDiamond1.x + blueDiamond1.width;
               addStrength.y = blueDiamond1.y - blueDiamond1.height / 2;
               background.addChild(addStrength);
            }
         }
         if(Boolean(value.inlayList) && value.inlayList.length > 0)
         {
            inlaySprite = createInlaySprite(value);
            inlaySprite.x = 22;
            inlaySprite.y = bgHeight + 5;
            bgHeight += inlaySprite.height;
            background.addChild(inlaySprite);
            if(!ItemFactory.isItemAYuLian(value.id))
            {
               tempInlayTF = new TextField();
               tempInlayTF.autoSize = TextFieldAutoSize.LEFT;
               tempInlayTF.text = CN.MTOOTIP_INLAY_ARRT;
               goldDiamond = new GoldDiamondIconF();
               goldDiamond.x = PADDING + tempInlayTF.width;
               goldDiamond.y = content3TF.y + content3TF.height - 19 + 5;
               goldDiamond.filters = ItemFactory.getInlayState(value.inlayList) ? null : Style.getDisableFilter();
               background.addChild(goldDiamond);
            }
         }
         formatCenter = new TextFormat();
         formatCenter.align = TextFormatAlign.CENTER;
         formatCenter.leading = 4;
         formatCenter5 = new TextFormat();
         formatCenter5.align = TextFormatAlign.LEFT;
         formatCenter5.leading = 4;
         line2 = new LineHPicF();
         line2.width = MAX_WIDTH;
         line2.x = PADDING;
         line2.y = bgHeight + 5;
         bgHeight += 5 + line2.height;
         background.addChild(line2);
         content5Text = "";
         if(value.crashTime > 0)
         {
            content5Text += setTextColor(CN.MTOOTIP_IS_STATE_POSUI,16711680);
            colorCrashTime = uint(Number(value.crashTime) * 1000 <= new Date().getTime() ? 16711680 : 16711680);
            content5Text += setTextColor("<br/>" + CN.MTOOTIP_USE_CASHSHOP,16777215);
            content5Text += setTextColor(CN.MTOOTIP_USE_DUAN_ZAO_ZHI_CHUI,16748800);
            content5Text += setTextColor(CN.MTOOTIP_USE_XUIFU_POSUI,16777215) + "<br/>";
         }
         if(Number(value.carve_id) == 0 && Number(value.carve_value) > 1000000000)
         {
            leftSeconds = int(Number(value.carve_value) - Math.floor(new Date().getTime() / 1000));
            if(leftSeconds > 0)
            {
               leftDays = int(leftSeconds / 86400);
               leftHours = int(leftSeconds % 86400 / 3600);
               leftMinutes = int(leftSeconds % 3600 / 60);
               leftSecs = leftSeconds % 60;
               content5Text += setTextColor("剩余时间：" + (leftDays > 0 ? leftDays + "天" : "") + leftHours + "小时" + leftMinutes + "分" + leftSecs + "秒",16763904) + "<br/>";
            }
            else
            {
               content5Text += setTextColor("已到期",16711680) + "<br/>";
            }
         }
         content5TF = new TextField();
         content5TF.setTextFormat(formatCenter5);
         content5TF.defaultTextFormat = formatCenter5;
         content5TF.width = MAX_WIDTH;
         content5TF.multiline = true;
         content5TF.x = PADDING;
         content5TF.y = bgHeight + 5;
         content5TF.htmlText = content5Text;
         content5TF.autoSize = TextFieldAutoSize.CENTER;
         bgHeight += 5 + content5TF.height;
         background.addChild(content5TF);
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
         content7Text = "";
         if(value.expiration > 0)
         {
            tick = function(param1:TimerEvent):void
            {
               var _loc3_:int = int(timeOutTime - 1);
               timeOutTime = _loc3_;
               content7TF.htmlText = content7Text + setTextColor(BaseUtil.getTimeOutTime(timeOutTime),65280);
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
               content7Text += setTextColor(BaseUtil.getCNDateString(value.expiration),16711680);
               content7TF.htmlText = content7Text;
            };
            content7TF = new TextField();
            content7TF.setTextFormat(formatCenter);
            content7TF.defaultTextFormat = formatCenter;
            content7TF.width = MAX_WIDTH;
            content7TF.height = 20;
            content7TF.x = PADDING;
            content7TF.y = bgHeight + 5;
            content7TF.textColor = 16711680;
            content7TF.autoSize = TextFieldAutoSize.CENTER;
            content7Text += setTextColor("<br/>" + CN.MTOOTIP_EXPIRATION,9349336);
            timeOutTime = BaseUtil.getLeftTime(value.expiration);
            if(timeOutTime > 0)
            {
               content7TF.htmlText = content7Text + setTextColor(BaseUtil.getTimeOutTime(timeOutTime),65280);
               time = new Timer(1000,timeOutTime);
               time.addEventListener(TimerEvent.TIMER,tick);
               time.addEventListener(TimerEvent.TIMER_COMPLETE,tickComplete);
               time.start();
            }
            else
            {
               content7Text += setTextColor(BaseUtil.getCNDateString(value.expiration),16711680);
               content7TF.htmlText = content7Text;
            }
            bgHeight += 5 + content7TF.height;
            background.addChild(content7TF);
         }
         content6Text = "";
         if(value.carve_id != 0)
         {
            content6Text += setTextColor(LangUtil.get("MTOOL_MIYIN_SHUXING") + "<br/>",16751126);
            keyinStr = "";
            objCarve = StringTool.getCarveValueConfig(value.carve_id);
            if(objCarve)
            {
               if(value.carve_value == objCarve.value_max)
               {
                  keyinStr += setTextColor("  " + objCarve.name + "   " + getKeYinStr(value.carve_type) + value.carve_value + "%" + LangUtil.get("MTOOTIP_MANMENGHUAN_ZHI"),65280);
               }
               else
               {
                  keyinStr += setTextColor("  " + objCarve.name + "   " + getKeYinStr(value.carve_type) + value.carve_value + "% （" + LangUtil.get("MTOOL_ZUIDA") + objCarve.value_max + "%）",65280);
               }
               keyinPercent = 1 - value.carve_value / objCarve.value_max;
            }
            content6Text += keyinStr;
         }
         content6TF = new TextField();
         content6TF.setTextFormat(formatCenter5);
         content6TF.defaultTextFormat = formatCenter5;
         content6TF.width = MAX_WIDTH;
         content6TF.multiline = true;
         content6TF.x = PADDING;
         content6TF.y = bgHeight;
         content6TF.htmlText = content6Text;
         content6TF.autoSize = TextFieldAutoSize.LEFT;
         bgHeight += 5 + content6TF.height;
         background.addChild(content6TF);
         if(value.carve_id != 0)
         {
            BaseLoading.showLoading(background,KEYIN_ICON_WIDTH,KEYIN_ICON_HEIGHT,new Point((MAX_WIDTH - KEYIN_ICON_WIDTH) / 2 + PADDING,bgHeight));
            uibmpObject = ImgUtil.getImg(ImgType.UIBmp,"KeYinTips");
            _value = ObjectAccessor.getFromObject(uibmpObject,["keyin" + value.carve_id,"value"]);
            iconKeyin = new ByteArrayImage();
            iconKeyin.data = _value;
            iconKeyin.x = (MAX_WIDTH - KEYIN_ICON_WIDTH) / 2 + PADDING;
            iconKeyin.y = bgHeight;
            iconKeyin.filters = Style.getDisableFilter();
            if(iconKeyin.imgReady)
            {
               BaseLoading.hideLoading(background);
            }
            else
            {
               iconKeyin.addEventListener(Event.COMPLETE,keyinComplete,false,0,true);
            }
            bgHeight += 5 + KEYIN_ICON_HEIGHT;
            iconKeyinCopy = new ByteArrayImage();
            iconKeyinCopy.data = _value;
            iconKeyinCopy.x = iconKeyin.x;
            iconKeyinCopy.y = iconKeyin.y;
            _mask = new Shape();
            _mask.graphics.clear();
            _mask.graphics.beginFill(16777215,0);
            _mask.graphics.drawRect(iconKeyinCopy.x,iconKeyinCopy.y,KEYIN_ICON_WIDTH - keyinPercent * KEYIN_ICON_WIDTH,KEYIN_ICON_HEIGHT);
            _mask.graphics.endFill();
            background.addChild(_mask);
            iconKeyinCopy.mask = _mask;
            background.addChild(iconKeyin);
            background.addChild(iconKeyinCopy);
         }
         background.width = MAX_WIDTH + PADDING * 2 - 3;
         background.height = bgHeight + PADDING;
         addReadabilityFill(background,background.width,background.height);
         return background;
      }
      
      private static function addReadabilityFill(param1:Sprite, param2:Number, param3:Number) : void
      {
         var _loc4_:Number = Math.abs(param1.scaleX) > 0 ? Math.abs(param1.scaleX) : 1;
         var _loc5_:Number = Math.abs(param1.scaleY) > 0 ? Math.abs(param1.scaleY) : 1;
         param1.graphics.beginFill(0,0.82);
         param1.graphics.drawRect(2 / _loc4_,2 / _loc5_,Math.max(0,param2 - 4) / _loc4_,Math.max(0,param3 - 4) / _loc5_);
         param1.graphics.endFill();
      }
      
      private static function getMythWuxingName(param1:int) : String
      {
         switch(param1)
         {
            case 1:
               return "水";
            case 2:
               return "风";
            case 3:
               return "火";
            case 4:
               return "土";
            case 5:
               return "雷";
            default:
               return "未定";
         }
      }
      
      private static function getMythStarText(param1:int, param2:int) : String
      {
         var _loc3_:String = "";
         var _loc4_:Array = decodeMythForgeHistory(param2);
         if(param1 >= 0 && _loc4_.length > param1)
         {
            _loc4_.splice(0,_loc4_.length - param1);
         }
         var _loc5_:int = 0;
         while(_loc5_ < _loc4_.length && _loc5_ < 5)
         {
            _loc3_ += _loc4_[_loc5_] >= 3 ? "♦" : (_loc4_[_loc5_] == 2 ? "◆" : "★");
            _loc5_++;
         }
         while(_loc5_ < 5)
         {
            _loc3_ += "☆";
            _loc5_++;
         }
         return _loc3_;
      }
      
      private static function decodeMythForgeHistory(param1:int) : Array
      {
         var _loc2_:Array = [];
         while(param1 > 0 && _loc2_.length < 5)
         {
            _loc2_.unshift(param1 % 10);
            param1 /= 10;
         }
         return _loc2_;
      }
      
      private static function getMythSkillName(param1:int) : String
      {
         switch(param1)
         {
            case 101:
               return "致命一击";
            case 102:
               return "破甲";
            case 103:
               return "致盲";
            case 104:
               return "噬元";
            case 105:
               return "窒息";
            case 201:
               return "生命封禁";
            case 202:
               return "击晕";
            case 203:
               return "连击";
            case 301:
               return "生命回复";
            case 302:
               return "反伤";
            case 401:
               return "眩晕抵抗";
            case 402:
               return "意志坚定";
            case 501:
               return "职业减伤";
            case 502:
               return "奥义减伤";
            case 503:
               return "世界减伤";
            case 601:
               return "瞬身";
            case 602:
               return "灵动";
            case 701:
               return "暴击之力";
            case 702:
               return "会心一击";
            case 703:
               return "致命一击";
            case 801:
               return "闪避之力";
            case 802:
               return "闪避强化";
            case 901:
               return "吸血";
            case 902:
               return "职业忍术增幅";
            case 903:
               return "职业忍术抵抗";
            case 1001:
               return "世界忍术增幅";
            case 1002:
               return "世界忍术抵抗";
            case 1101:
               return "生之力";
            case 1102:
               return "急救";
            case 1201:
               return "查克拉回复";
            case 1202:
               return "查克拉续航";
            case 1203:
               return "查克拉爆发";
            default:
               return "未识别特技";
         }
      }
      
      private static function getMythActivationHint(param1:*) : String
      {
         if(!param1 || !param1.hasOwnProperty("mythWuxing") || int(param1.mythWuxing) <= 0)
         {
            return "";
         }
         var _loc2_:Object = getActivationRule(int(param1.id));
         if(!_loc2_)
         {
            return "激活状态：待校验";
         }
         var _loc3_:int = getPrevWuxing(int(param1.mythWuxing));
         var _loc4_:EqpData = getEquippedByPosition(int(_loc2_.source1));
         var _loc5_:EqpData = getEquippedByPosition(int(_loc2_.source2));
         if(Boolean(_loc4_) && _loc4_.mythWuxing == _loc3_ || Boolean(_loc5_) && _loc5_.mythWuxing == _loc3_)
         {
            return "<font color=\'#00aa00\'>激活状态：已激活</font>";
         }
         return "<font color=\'#666666\'>激活状态：需要【" + getMythWuxingName(_loc3_) + "】" + _loc2_.name1 + "或" + _loc2_.name2 + "</font>";
      }
      
      private static function formatMythInfoLine(param1:String, param2:*, param3:uint) : String
      {
         if(ItemFactory.isMythRainbowItem(param2))
         {
            return ItemFactory.getMythRainbowPlusAttrHtml(param1);
         }
         return setTextColor(param1,param3);
      }
      
      private static function getMythDisplayColor(param1:*) : uint
      {
         var _loc2_:int = 1;
         if(Boolean(param1) && param1.hasOwnProperty("aptitude"))
         {
            _loc2_ = int(param1.aptitude);
         }
         if(_loc2_ > 5)
         {
            _loc2_ = 5;
         }
         if(_loc2_ < 1)
         {
            _loc2_ = 1;
         }
         return EqpData.APTITUDE_COLORS[_loc2_];
      }
      
      private static function getEquippedByPosition(param1:int) : EqpData
      {
         var _loc2_:Object = API.dataCenter.getItemBySlot(param1,0);
         return ItemFactory.IItem2ItemData(_loc2_) as EqpData;
      }
      
      private static function getPrevWuxing(param1:int) : int
      {
         switch(param1)
         {
            case 1:
               return 5;
            case 2:
               return 1;
            case 3:
               return 2;
            case 4:
               return 3;
            case 5:
               return 4;
            default:
               return 0;
         }
      }
      
      private static function getActivationRule(param1:int) : Object
      {
         switch(EquipmentPosition.getItemEquipPosition(param1))
         {
            case EquipmentPosition.EquipA:
               return {
                  "source1":EquipmentPosition.EquipB,
                  "source2":EquipmentPosition.EquipD,
                  "name1":"手套",
                  "name2":"护额"
               };
            case EquipmentPosition.EquipB:
               return {
                  "source1":EquipmentPosition.EquipA,
                  "source2":EquipmentPosition.EquipI,
                  "name1":"武器",
                  "name2":"戒指"
               };
            case EquipmentPosition.EquipC:
               return {
                  "source1":EquipmentPosition.EquipD,
                  "source2":EquipmentPosition.EquipK,
                  "name1":"护额",
                  "name2":"忍包"
               };
            case EquipmentPosition.EquipD:
               return {
                  "source1":EquipmentPosition.EquipC,
                  "source2":EquipmentPosition.EquipG,
                  "name1":"衣服",
                  "name2":"斗笠"
               };
            case EquipmentPosition.EquipE:
               return {
                  "source1":EquipmentPosition.EquipF,
                  "source2":EquipmentPosition.EquipJ,
                  "name1":"靴子",
                  "name2":"手环"
               };
            case EquipmentPosition.EquipF:
               return {
                  "source1":EquipmentPosition.EquipE,
                  "source2":EquipmentPosition.EquipH,
                  "name1":"护腰",
                  "name2":"项链"
               };
            case EquipmentPosition.EquipG:
               return {
                  "source1":EquipmentPosition.EquipC,
                  "source2":EquipmentPosition.EquipD,
                  "name1":"衣服",
                  "name2":"护额"
               };
            case EquipmentPosition.EquipH:
               return {
                  "source1":EquipmentPosition.EquipG,
                  "source2":EquipmentPosition.EquipF,
                  "name1":"斗笠",
                  "name2":"靴子"
               };
            case EquipmentPosition.EquipI:
               return {
                  "source1":EquipmentPosition.EquipJ,
                  "source2":EquipmentPosition.EquipB,
                  "name1":"手环",
                  "name2":"手套"
               };
            case EquipmentPosition.EquipJ:
               return {
                  "source1":EquipmentPosition.EquipI,
                  "source2":EquipmentPosition.EquipE,
                  "name1":"戒指",
                  "name2":"护腰"
               };
            case EquipmentPosition.EquipK:
               return {
                  "source1":EquipmentPosition.EquipL,
                  "source2":EquipmentPosition.EquipC,
                  "name1":"斗篷",
                  "name2":"衣服"
               };
            case EquipmentPosition.EquipL:
               return {
                  "source1":EquipmentPosition.EquipK,
                  "source2":EquipmentPosition.EquipI,
                  "name1":"忍包",
                  "name2":"戒指"
               };
            default:
               return null;
         }
      }
      
      private static function hasExtraAttributes(param1:Object) : Boolean
      {
         if(!param1)
         {
            return false;
         }
         return !isTransformCardItem(param1) && (Boolean(param1.specialAttrList) && param1.specialAttrList.length > 0 || Boolean(param1.specialEffectType) || Boolean(param1.afterimageFlag)) || Boolean(param1.mythAttrList) && param1.mythAttrList.length > 0;
      }
      
      private static function isTransformCardItem(param1:Object) : Boolean
      {
         return Boolean(param1) && (int(param1.itemId / 10000) == 121 || int(param1.itemId / 10000) == 205);
      }
      
      private static function createExtraAttributeGroup(param1:Object, param2:String = "") : Sprite
      {
         var _loc11_:Object = null;
         var _loc3_:Sprite = new Sprite();
         var _loc4_:TextFormat = new TextFormat();
         var _loc5_:TextField = new TextField();
         var _loc6_:String = "";
         var _loc7_:String = "";
         var _loc8_:int = 0;
         var _loc9_:Boolean = false;
         var _loc10_:uint = 0;
         var _loc12_:Array = [];
         var _loc13_:int = -1;
         var _loc14_:int = -1;
         var _loc15_:Sprite = null;
         var _loc16_:Number = 0;
         var _loc17_:int = 0;
         var _loc18_:Sprite = null;
         var _loc19_:String = null;
         var _loc20_:TextField = null;
         var _loc21_:TextFormat = null;
         if(param2 != "")
         {
            _loc21_ = new TextFormat();
            _loc21_.align = TextFormatAlign.CENTER;
            _loc21_.color = 16751126;
            _loc21_.size = 12;
            _loc21_.font = LangUtil.get("COMMON_FONT");
            _loc20_ = new TextField();
            _loc20_.defaultTextFormat = _loc21_;
            _loc20_.width = MAX_WIDTH;
            _loc20_.height = 20;
            _loc20_.x = PADDING;
            _loc20_.y = 0;
            _loc20_.selectable = false;
            _loc20_.mouseEnabled = false;
            _loc20_.text = param2;
            _loc3_.addChild(_loc20_);
         }
         if(!isTransformCardItem(param1) && (Boolean(param1.specialAttrList) && param1.specialAttrList.length > 0 || Boolean(param1.specialEffectType) || Boolean(param1.afterimageFlag)))
         {
            if(_loc6_ != "")
            {
               _loc6_ += "<br/>";
            }
            _loc6_ += setTextColor("特性属性 ⚡",16751126);
            _loc7_ = "";
            _loc8_ = 0;
            _loc9_ = int(param1.itemId / 10000) == 121 || int(param1.itemId / 10000) == 205;
            for each(_loc11_ in param1.specialAttrList)
            {
               _loc7_ += "<br/>　" + getBaseAttrName(_loc11_.subAttrType) + "　+" + _loc11_.subArrtValue;
               if((_loc9_ && _loc8_ < 4 || !_loc9_ && _loc8_ < 3) && _loc11_.subArrtValue > 0)
               {
                  _loc7_ += "%";
               }
               _loc8_++;
            }
            if(param1.specialEffectType == 1)
            {
               _loc7_ += "<br/>　牛鬼の力：攻击时无论是否命中，回复自身2%血量";
            }
            else if(param1.specialEffectType == 2)
            {
               _loc7_ += "<br/>　守鹤の力：攻击时2%概率获得特殊buff，提升10%防御，持续5秒";
            }
            else if(param1.specialEffectType == 3)
            {
               _loc7_ += "<br/>　矶抚の力：攻击时2%概率获得特殊buff，提升10%攻击，持续5秒";
            }
            if(param1.afterimageFlag > 0)
            {
               _loc7_ += "<br/>　残影显现!(特殊效果)";
            }
            _loc6_ += setTextColor(_loc7_,EqpData.APTITUDE_COLORS[param1.aptitude]);
         }
         if(Boolean(param1.mythAttrList) && param1.mythAttrList.length > 0)
         {
            if(_loc6_ != "")
            {
               _loc6_ += "<br/>";
            }
            _loc6_ += setTextColor("神话特殊属性 (" + int(param1.mythForgeCount) + "/5)",16751126);
            _loc10_ = uint(ItemFactory.isMythRainbowItem(param1) ? 16751126 : getMythDisplayColor(param1));
            if(ItemFactory.isMythRainbowItem(param1))
            {
               _loc13_ = getHtmlLineCount(_loc6_);
            }
            if(param1.hasOwnProperty("mythForgeType"))
            {
               _loc14_ = getHtmlLineCount(_loc6_);
               _loc7_ = "　神话星级：";
               if(ItemFactory.isMythRainbowItem(param1))
               {
                  _loc6_ += "<br/>" + _loc7_;
                  _loc12_.push(_loc7_);
               }
               else
               {
                  _loc6_ += "<br/>" + setTextColor(_loc7_,_loc10_);
               }
            }
            if(param1.hasOwnProperty("mythSkillId") && int(param1.mythSkillId) > 0)
            {
               _loc7_ = "　神话特技：" + getMythSkillName(int(param1.mythSkillId)) + " Lv." + int(param1.mythSkillLevel);
               if(ItemFactory.isMythRainbowItem(param1))
               {
                  _loc6_ += "<br/>" + _loc7_;
                  _loc12_.push(_loc7_);
               }
               else
               {
                  _loc6_ += "<br/>" + setTextColor(_loc7_,_loc10_);
               }
            }
            if(param1.hasOwnProperty("mythWuxing") && int(param1.mythWuxing) > 0)
            {
               _loc7_ = "　五行：" + getMythWuxingName(int(param1.mythWuxing)) + " Lv." + int(param1.mythWuxingLevel);
               if(ItemFactory.isMythRainbowItem(param1))
               {
                  _loc6_ += "<br/>" + _loc7_;
                  _loc12_.push(_loc7_);
               }
               else
               {
                  _loc6_ += "<br/>" + setTextColor(_loc7_,_loc10_);
               }
            }
            _loc7_ = "";
            for each(_loc11_ in param1.mythAttrList)
            {
               _loc19_ = "　" + getBaseAttrName(_loc11_.subAttrType) + "　+" + _loc11_.subArrtValue + "%";
               _loc7_ += "<br/>" + _loc19_;
               if(ItemFactory.isMythRainbowItem(param1))
               {
                  _loc12_.push(_loc19_);
               }
            }
            if(ItemFactory.isMythRainbowItem(param1))
            {
               _loc6_ += setTextColor(_loc7_,0);
            }
            else
            {
               _loc6_ += setTextColor(_loc7_,getMythDisplayColor(param1));
            }
            if(param1.hasOwnProperty("mythWuxing") && int(param1.mythWuxing) > 0)
            {
               _loc6_ += "<br/>" + getMythActivationHint(param1);
            }
         }
         _loc4_.leading = 4;
         _loc5_.setTextFormat(_loc4_);
         _loc5_.defaultTextFormat = _loc4_;
         _loc5_.multiline = true;
         _loc5_.wordWrap = true;
         _loc5_.htmlText = "<font face=\'" + LangUtil.get("COMMON_FONT") + "\' size=\'12\'>" + _loc6_ + "</font>";
         _loc5_.width = MAX_WIDTH;
         _loc5_.x = PADDING;
         _loc5_.y = _loc20_ ? _loc20_.height : 0;
         _loc5_.autoSize = TextFieldAutoSize.LEFT;
         _loc3_.addChild(_loc5_);
         if(Boolean(param1.mythAttrList) && param1.mythAttrList.length > 0 && param1.hasOwnProperty("mythForgeType"))
         {
            _loc15_ = createMythStarSprite(int(param1.mythForgeType),param1.hasOwnProperty("mythForgeCount") ? int(param1.mythForgeCount) : -1);
            _loc15_.x = PADDING + 72;
            _loc15_.y = _loc5_.y + 1;
            _loc14_ = getTextLineIndex(_loc5_,"神话星级",_loc14_);
            if(_loc14_ >= 0)
            {
               _loc16_ = 0;
               _loc17_ = 0;
               while(_loc17_ < _loc14_ && _loc17_ < _loc5_.numLines)
               {
                  _loc16_ += _loc5_.getLineMetrics(_loc17_).height;
                  _loc17_++;
               }
               _loc15_.y += _loc16_;
            }
            _loc3_.addChild(_loc15_);
         }
         if(ItemFactory.isMythRainbowItem(param1) && _loc12_.length > 0 && _loc13_ >= 0)
         {
            _loc18_ = createMythRainbowPlusAttrOverlay(_loc5_,_loc12_,_loc13_);
            _loc18_.x = _loc5_.x;
            _loc18_.y = _loc5_.y;
            _loc3_.addChild(_loc18_);
         }
         _loc3_.graphics.beginFill(0,0);
         _loc3_.graphics.drawRect(0,0,MAX_WIDTH + PADDING * 2 - 3,_loc5_.y + _loc5_.height);
         _loc3_.graphics.endFill();
         return _loc3_;
      }
      
      private static function createExtraAttributesPanel(param1:Object, param2:String = "") : Sprite
      {
         if(!hasExtraAttributes(param1))
         {
            return null;
         }
         var _loc3_:Sprite = new Sprite();
         var _loc4_:Sprite = new ToolTip_background();
         var _loc5_:Sprite = createExtraAttributeGroup(param1,param2);
         _loc3_.addChild(_loc4_);
         _loc5_.y = PADDING;
         _loc3_.addChild(_loc5_);
         _loc4_.width = MAX_WIDTH + PADDING * 2 - 3;
         _loc4_.height = PADDING + _loc5_.height + PADDING;
         addReadabilityFill(_loc4_,_loc4_.width,_loc4_.height);
         return _loc3_;
      }
      
      private static function createCombinedExtraAttributesPanel(param1:Object, param2:Object) : Sprite
      {
         var _loc8_:Sprite = null;
         var _loc3_:Boolean = hasExtraAttributes(param1);
         var _loc4_:Boolean = hasExtraAttributes(param2);
         if(!_loc3_ && !_loc4_)
         {
            return null;
         }
         var _loc5_:Sprite = new Sprite();
         var _loc6_:Sprite = new ToolTip_background();
         var _loc7_:Number = PADDING;
         _loc5_.addChild(_loc6_);
         if(_loc3_)
         {
            _loc8_ = createExtraAttributeGroup(param1,"当前查看装备");
            _loc8_.y = _loc7_;
            _loc5_.addChild(_loc8_);
            _loc7_ += _loc8_.height;
         }
         if(_loc3_ && _loc4_)
         {
            var _loc9_:Sprite = new LineHPicF();
            _loc9_.width = MAX_WIDTH;
            _loc9_.x = PADDING;
            _loc9_.y = _loc7_ + 5;
            _loc5_.addChild(_loc9_);
            _loc7_ += 10 + _loc9_.height;
         }
         if(_loc4_)
         {
            _loc8_ = createExtraAttributeGroup(param2,"已装备");
            _loc8_.y = _loc7_;
            _loc5_.addChild(_loc8_);
            _loc7_ += _loc8_.height;
         }
         _loc6_.width = MAX_WIDTH + PADDING * 2 - 3;
         _loc6_.height = _loc7_ + PADDING;
         addReadabilityFill(_loc6_,_loc6_.width,_loc6_.height);
         return _loc5_;
      }
      
      public static function createEqpTip(param1:Object, param2:Object) : Sprite
      {
         var _loc4_:Sprite = null;
         var _loc5_:Sprite = null;
         var _loc8_:Sprite = null;
         var _loc9_:Sprite = null;
         var _loc3_:Sprite = new Sprite();
         var _loc6_:int = 0;
         var _loc7_:int = 0;
         var _loc10_:Boolean = isTransformCardItem(param1) || isTransformCardItem(param2);
         var _loc11_:Boolean = SysCfg.getInstance().splitEquipExtraTooltip && !_loc10_;
         var _loc12_:Boolean = _loc11_ && SysCfg.getInstance().equipExtraTooltipColumns == 4;
         if(_loc12_ && Boolean(param1) && Boolean(param2))
         {
            _loc8_ = createExtraAttributesPanel(param1,"当前查看装备");
            if(_loc8_)
            {
               _loc8_.x = _loc6_;
               _loc3_.addChild(_loc8_);
               _loc6_ += _loc8_.width;
               _loc7_ = _loc8_.height;
            }
         }
         if(param1)
         {
            _loc4_ = createEqpTipSprite(param1,_loc10_);
            _loc4_.x = _loc6_;
            _loc3_.addChild(_loc4_);
            _loc6_ += _loc4_.width;
            if(_loc4_.height > _loc7_)
            {
               _loc7_ = _loc4_.height;
            }
         }
         if(param2)
         {
            param2.compareSuffixHtml = CN.EQUIPMENT_ALREADY;
            _loc5_ = createEqpTipSprite(param2,_loc10_);
            delete param2.compareSuffixHtml;
            _loc5_.x = _loc6_;
            _loc3_.addChild(_loc5_);
            _loc6_ += _loc5_.width;
            if(_loc5_.height > _loc7_)
            {
               _loc7_ = _loc5_.height;
            }
         }
         if(_loc11_)
         {
            if(Boolean(param1) && Boolean(param2))
            {
               _loc9_ = _loc12_ ? createExtraAttributesPanel(param2,"已装备") : createCombinedExtraAttributesPanel(param1,param2);
               if(_loc9_)
               {
                  _loc9_.x = _loc6_;
                  _loc3_.addChild(_loc9_);
                  _loc6_ += _loc9_.width;
                  if(_loc9_.height > _loc7_)
                  {
                     _loc7_ = _loc9_.height;
                  }
               }
            }
            else
            {
               _loc8_ = createExtraAttributesPanel(param1 ? param1 : param2);
               if(_loc8_)
               {
                  _loc8_.x = _loc6_;
                  _loc3_.addChild(_loc8_);
                  _loc6_ += _loc8_.width;
                  if(_loc8_.height > _loc7_)
                  {
                     _loc7_ = _loc8_.height;
                  }
               }
            }
         }
         _loc3_.graphics.beginFill(0,0);
         _loc3_.graphics.drawRect(0,0,_loc6_,_loc7_);
         _loc3_.graphics.endFill();
         return _loc3_;
      }
      
      private static function createStarSprite(param1:int, param2:Boolean = false) : Sprite
      {
         var _loc4_:Sprite = null;
         var _loc6_:Sprite = null;
         var _loc3_:Sprite = new Sprite();
         param1 = param2 ? 10 : param1;
         var _loc5_:int = 0;
         while(_loc5_ < param1)
         {
            if(_loc5_ < 10)
            {
               _loc4_ = new StarLevelIconF();
            }
            else
            {
               _loc4_ = new BlueDiamondIconF();
            }
            _loc4_.x = int(_loc5_ % 10) * _loc4_.width;
            _loc4_.y = int(_loc5_ / 10) * 18;
            _loc3_.addChild(_loc4_);
            _loc5_++;
         }
         if(param2)
         {
            _loc6_ = new BlueDiamondIconF();
            _loc6_.x = _loc3_.width;
            _loc6_.y = 2;
            _loc3_.addChild(_loc6_);
         }
         return _loc3_;
      }
      
      private static function createMythStarSprite(param1:int, param2:int = -1) : Sprite
      {
         var _loc3_:Array = decodeMythForgeHistory(param1);
         if(param2 >= 0 && _loc3_.length > param2)
         {
            _loc3_.splice(0,_loc3_.length - param2);
         }
         var _loc4_:Sprite = new Sprite();
         var _loc5_:Sprite = null;
         var _loc6_:int = 0;
         while(_loc6_ < _loc3_.length && _loc6_ < 5)
         {
            if(_loc3_[_loc6_] >= 3)
            {
               _loc5_ = new GoldDiamondIconF();
            }
            else if(_loc3_[_loc6_] == 2)
            {
               _loc5_ = new BlueDiamondIconF();
            }
            else
            {
               _loc5_ = new StarLevelIconF();
            }
            _loc5_.x = _loc6_ * 12;
            _loc5_.y = 0;
            _loc4_.addChild(_loc5_);
            _loc6_++;
         }
         while(_loc6_ < 5)
         {
            _loc5_ = new StarHollowF();
            _loc5_.x = _loc6_ * 12;
            _loc5_.y = 0;
            _loc4_.addChild(_loc5_);
            _loc6_++;
         }
         return _loc4_;
      }
      
      private static function createInlaySprite(param1:Object) : Sprite
      {
         var _loc3_:MovieClip = null;
         var _loc4_:int = 0;
         var _loc5_:TextField = null;
         var _loc6_:int = 0;
         var _loc7_:Object = null;
         var _loc2_:Sprite = new Sprite();
         _loc2_.graphics.beginFill(16711680,0);
         _loc2_.graphics.drawRect(0,0,10,10);
         _loc2_.graphics.endFill();
         for each(_loc7_ in param1.inlayList)
         {
            _loc3_ = PicTool.getItemPic(_loc7_.stoneId);
            if(_loc3_)
            {
               _loc3_.y = _loc4_ - 6;
               _loc3_.width = _loc3_.height = 22;
            }
            _loc5_ = new TextField();
            _loc5_.textColor = 16751126;
            _loc5_.defaultTextFormat = new TextFormat(LangUtil.get("COMMON_FONT"),12,16751126);
            _loc5_.autoSize = TextFieldAutoSize.LEFT;
            if(ItemFactory.isItemAYuLian(param1.id))
            {
               _loc5_.text = StringTool.getItemString(_loc7_.stoneId) + StringTool.getSkillString(_loc7_.skillId) + "+" + _loc7_.attrValue + LangUtil.get("MTOOL_TIPITEM_CENG");
            }
            else
            {
               _loc5_.text = StringTool.getItemString(_loc7_.stoneId) + getBaseAttrName(_loc7_.attrType) + "+" + _loc7_.attrValue;
            }
            _loc5_.setTextFormat(_loc5_.defaultTextFormat);
            _loc5_.x = 20;
            _loc5_.y = _loc4_;
            _loc4_ += 18;
            _loc6_ = _loc3_.width + _loc5_.width;
            _loc2_.addChild(_loc3_);
            _loc2_.addChild(_loc5_);
         }
         _loc2_.graphics.beginFill(0,0);
         _loc2_.graphics.drawRect(0,0,_loc6_,_loc4_);
         _loc2_.graphics.endFill();
         return _loc2_;
      }
      
      private static function createMythRainbowPlusAttrOverlay(param1:TextField, param2:Array, param3:int) : Sprite
      {
         var _loc4_:Sprite = new Sprite();
         var _loc5_:int = 0;
         var _loc6_:int = 0;
         var _loc7_:* = null;
         var _loc8_:GradientTextField = null;
         var _loc9_:TextFormat = new TextFormat();
         var _loc10_:Number = 0;
         var _loc11_:int = 0;
         var _loc12_:int = 0;
         var _loc13_:int = -1;
         _loc9_.size = 12;
         _loc9_.font = LangUtil.get("COMMON_FONT");
         while(_loc5_ < param2.length)
         {
            _loc13_ = param1.text.indexOf(param2[_loc5_],_loc12_);
            if(_loc13_ >= 0)
            {
               _loc6_ = param1.getLineIndexOfChar(_loc13_);
               _loc12_ = _loc13_ + param2[_loc5_].length;
            }
            else
            {
               _loc6_ = param3 + _loc5_;
            }
            if(_loc6_ >= param1.numLines)
            {
               break;
            }
            _loc7_ = param1.getLineMetrics(_loc6_);
            _loc10_ = 0;
            _loc11_ = 0;
            while(_loc11_ < _loc6_)
            {
               _loc10_ += param1.getLineMetrics(_loc11_).height;
               _loc11_++;
            }
            _loc8_ = new GradientTextField(0,_loc9_);
            _loc8_.colors = ItemFactory.ZB_LINGHUA_TRUE_COLORS;
            _loc8_.alphas = ItemFactory.ZB_LINGHUA_TRUE_ALPHAS;
            _loc8_.ratios = ItemFactory.ZB_LINGHUA_TRUE_RATIOS;
            _loc8_.text = param2[_loc5_];
            _loc8_.x = 0;
            _loc8_.y = _loc10_;
            _loc4_.addChild(_loc8_);
            _loc5_++;
         }
         return _loc4_;
      }
      
      private static function getTextLineIndex(param1:TextField, param2:String, param3:int) : int
      {
         var _loc4_:int = -1;
         if(Boolean(param1) && Boolean(param2))
         {
            _loc4_ = param1.text.indexOf(param2);
            if(_loc4_ >= 0)
            {
               return param1.getLineIndexOfChar(_loc4_);
            }
         }
         return param3;
      }
      
      private static function getHtmlLineCount(param1:String) : int
      {
         var _loc2_:String = null;
         if(param1 == null || param1 == "")
         {
            return 0;
         }
         _loc2_ = param1.split("<br/>").join("\n");
         _loc2_ = _loc2_.split("<br>").join("\n");
         _loc2_ = _loc2_.replace(/\r/g,"\n");
         return _loc2_.split("\n").length;
      }
   }
}

