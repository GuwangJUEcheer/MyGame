package com.mxw.uifl.controls.huodong.chunjiehuodong
{
   import com.mxw.common.API;
   import com.mxw.common.ImgUtil;
   import com.mxw.common.data.items.ItemData;
   import com.mxw.common.data.items.ItemFactory;
   import com.mxw.common.gameCommon.utils.ObjectAccessor;
   import com.mxw.common.tools.ImgType;
   import com.mxw.common.tools.LangUtil;
   import com.mxw.common.ui.UIConfig;
   import com.mxw.common.ui.passtimer.CommonPassTimer;
   import com.mxw.uifl.base.controls.MButton3;
   import com.mxw.uifl.base.controls.MGlowLabel;
   import com.mxw.uifl.base.controls.MUIComponent;
   import com.mxw.uifl.base.controls.ProgramButton;
   import com.mxw.uifl.controls.juedou.PrizeItemInfo;
   import com.mxw.uifl.controls.prize.PrizeItemCell;
   import flash.display.Sprite;
   import flash.events.MouseEvent;
   import flash.system.ApplicationDomain;
   
   public class QianDaoPanel extends MUIComponent
   {
      
      private var _sysTime:Number;
      
      private var _endTime:Number;
      
      private var _mouthLabel:Sprite;
      
      private var _date:Date;
      
      private var endDate:int;
      
      private var _qianDaoBtn:MButton3;
      
      private var startDate:int;
      
      private var _dateBg:Sprite;
      
      private var endYear:int;
      
      private var startMonth:int;
      
      private var startYear:int;
      
      private var _lingQuBtn:ProgramButton;
      
      private var _prizeDesc:MGlowLabel;
      
      private var _qianDaoDays:Array;
      
      private var _prizeArr:Array;
      
      private var _startTime:Number;
      
      private var _passTime:CommonPassTimer;
      
      private var _onlineTime:Number;
      
      private var endMonth:int;
      
      private var _lingFinalPrize:Boolean;
      
      private var _dayCells:Array;
      
      private var _piPeiTxt:Sprite;
      
      private var _itemCells:Array;
      
      public function QianDaoPanel(param1:Number, param2:Array, param3:Number, param4:Number, param5:Number, param6:Boolean)
      {
         this._sysTime = param1;
         this._qianDaoDays = param2;
         this._startTime = param3;
         this._endTime = param4;
         this._onlineTime = param5;
         this._lingFinalPrize = param6;
         super();
      }
      
      public function updateView(param1:Number, param2:Array, param3:Number, param4:Number, param5:Number, param6:Boolean) : void
      {
         var _loc20_:DateInfo = null;
         var _loc21_:DayCell = null;
         if(this._passTime)
         {
            if(ChunJieHuoDongManager.getInstance().oldOnlineTime != param5)
            {
               this._onlineTime = param5;
               this._passTime.passTime = param5;
            }
         }
         this._lingFinalPrize = param6;
         this.updateBtnStats();
         this._date = new Date(param1);
         var _loc7_:Date = new Date(param3);
         this.startYear = _loc7_.fullYear;
         this.startMonth = _loc7_.month;
         this.startDate = _loc7_.date;
         var _loc8_:Date = new Date(param4);
         this.endYear = _loc8_.fullYear;
         this.endMonth = _loc8_.month;
         this.endDate = _loc8_.date;
         this._mouthLabel = this.getMonthIcon(this._date.month);
         this._mouthLabel.x = this._dateBg.x;
         this._mouthLabel.y = UIConfig.CONTENT_GAP;
         addChild(this._mouthLabel);
         var _loc9_:Array = this.getPreMouthDays(this._date.fullYear,this._date.month);
         var _loc10_:Array = this.getNextMouthDays(this._date.fullYear,this._date.month);
         var _loc11_:Array = this.getCurMouthDays(this._date.fullYear,this._date.month);
         var _loc12_:Array = _loc9_.concat(_loc11_);
         var _loc13_:Array = _loc12_.concat(_loc10_);
         var _loc14_:int = this.getStartDayIndex(_loc13_);
         if(_loc14_ == -1)
         {
            return;
         }
         var _loc15_:int = (_loc13_[_loc14_] as DateInfo).day;
         if(_loc15_ != 0)
         {
            _loc14_ -= _loc15_;
         }
         this._dayCells = [];
         var _loc16_:Array = _loc13_.slice(_loc14_,_loc14_ + 21);
         var _loc17_:int = 0;
         var _loc18_:int = 0;
         var _loc19_:int = 0;
         while(_loc19_ < _loc16_.length)
         {
            _loc20_ = _loc16_[_loc19_];
            _loc21_ = new DayCell();
            _loc21_.x = _loc17_ * _loc21_.width + 3;
            _loc21_.y = _loc18_ * _loc21_.height + 41;
            _loc21_.dateInfo = _loc20_;
            _loc21_.setDate(_loc20_.date.toString());
            this._dateBg.addChild(_loc21_);
            _loc17_ += 1;
            _loc21_.setEnable();
            if(_loc20_.month == this.startMonth && _loc20_.date < this.startDate || _loc20_.month != this.startMonth && _loc20_.date > this.startDate)
            {
               _loc21_.setUnEnable();
            }
            if(_loc20_.month == this.startMonth && _loc20_.date > this.endDate || _loc20_.month != this.startMonth && _loc20_.date < this.endDate)
            {
               _loc21_.setUnEnable();
            }
            if(_loc20_.month == this._date.month && _loc20_.date == this._date.date)
            {
               _loc21_.setCurDay();
            }
            if(this.isQianDaoByDay(param2,_loc20_.date))
            {
               _loc21_.setQiaoDao();
            }
            if(_loc17_ > 6)
            {
               _loc17_ = 0;
               _loc18_ += 1;
            }
            this._dayCells.push(_loc21_);
            _loc19_++;
         }
      }
      
      public function qianDaoNow() : void
      {
         this.qiandao(this._date.fullYear,this._date.month,this._date.date);
      }
      
      private function isQianDaoByDay(param1:Array, param2:int) : Boolean
      {
         var _loc3_:Boolean = false;
         if(param1.indexOf(param2) != -1)
         {
            _loc3_ = true;
         }
         return _loc3_;
      }
      
      private function updateBtnStats() : void
      {
         this._lingQuBtn.enabled = !this._lingFinalPrize;
      }
      
      override protected function createChildren() : void
      {
         var _loc7_:MGlowLabel = null;
         var _loc8_:Object = null;
         var _loc9_:PrizeItemInfo = null;
         setSize(415,300);
         this._dateBg = new MPane_background();
         this._dateBg.width = 418;
         this._dateBg.height = 135;
         this._dateBg.x = 30;
         this._dateBg.y = 50;
         addChild(this._dateBg);
         var _loc1_:Class = ApplicationDomain.currentDomain.getDefinition("UISwf_OldPlayerHuiGui_titleBg") as Class;
         var _loc2_:Sprite = new _loc1_() as Sprite;
         _loc2_.width = 412;
         _loc2_.x = 3;
         _loc2_.y = 3;
         this._dateBg.addChild(_loc2_);
         var _loc3_:Array = LangUtil.get("OLDPLAYER_WEEKDAYS_LABEL").split("#");
         var _loc4_:uint = 0;
         while(_loc4_ < _loc3_.length)
         {
            _loc7_ = new MGlowLabel();
            _loc7_.adjustContent = false;
            _loc7_.align = "center";
            _loc7_.fontSize = 16;
            _loc7_.width = 59;
            _loc7_.height = 30;
            _loc7_.text = _loc3_[_loc4_];
            _loc7_.color = 16775101;
            _loc7_.setPosition(_loc4_ * 59,_loc2_.y + UIConfig.BORDER_GAP);
            this._dateBg.addChild(_loc7_);
            _loc4_++;
         }
         this._passTime = new CommonPassTimer(LangUtil.get("QIANDAO_PASSTIME"),LangUtil.get("QIANDAO_PASSTIME_OVER"),true);
         this._passTime.label.fontSize = 18;
         this._passTime.label.color = 16775101;
         this._passTime.label.align = "left";
         this._passTime.label.width = this._dateBg.width - UIConfig.btn_width_four;
         this._passTime.label.height = 40;
         this._passTime.passTime = this._onlineTime;
         this._passTime.start();
         this._passTime.x = this._dateBg.x;
         this._passTime.y = this._dateBg.y + this._dateBg.height + 10;
         this._passTime.mouseChildren = this._passTime.mouseEnabled = false;
         addChild(this._passTime);
         this._qianDaoBtn = new MButtonF();
         this._qianDaoBtn.width = UIConfig.btn_width_four;
         this._qianDaoBtn.x = this._passTime.x + this._passTime.width;
         this._qianDaoBtn.y = this._passTime.y;
         this._qianDaoBtn.text = LangUtil.get("CHUNJIEHUODONG_TAB_1");
         this._qianDaoBtn.addEventListener(MouseEvent.CLICK,this.qianDaoHandler);
         addChild(this._qianDaoBtn);
         this._prizeDesc = new MGlowLabel();
         this._prizeDesc.adjustContent = false;
         this._prizeDesc.setSize(this._dateBg.width,20);
         this._prizeDesc.setPosition(this._dateBg.x,this._passTime.y + this._passTime.height);
         this._prizeDesc.color = 16775101;
         this._prizeDesc.text = LangUtil.get("QIANDAO_PRIZEDESC");
         addChild(this._prizeDesc);
         this._prizeArr = [];
         var _loc5_:Object = ImgUtil.getImg(ImgType.Huodong,"chunjie");
         if(_loc5_)
         {
            _loc5_ = ObjectAccessor.getFromObject(_loc5_,["checkIn","prize","final"]);
         }
         if(_loc5_)
         {
            for each(_loc8_ in _loc5_)
            {
               _loc9_ = new PrizeItemInfo();
               _loc9_.itemid = _loc8_["itemId"];
               _loc9_.count = _loc8_["itemCnt"];
               this._prizeArr.push(_loc9_);
            }
         }
         this._itemCells = [];
         this.showItemView(this._prizeArr);
         this._lingQuBtn = new ProgramButton();
         this._lingQuBtn.style = {"upSkin":"UISwf_ChunJieHuoDong_lingquBg"};
         this._lingQuBtn.x = this._dateBg.x + this._dateBg.width - this._lingQuBtn.width;
         this._lingQuBtn.y = this._prizeDesc.y + this._prizeDesc.height + 10;
         this._lingQuBtn.addEventListener(MouseEvent.CLICK,this.lingQuHandler);
         addChild(this._lingQuBtn);
         var _loc6_:Class = ApplicationDomain.currentDomain.getDefinition("UISwf_ChunJieHuoDong_lingqutxt") as Class;
         this._piPeiTxt = new _loc6_() as Sprite;
         this._piPeiTxt.x = (this._lingQuBtn.width - this._piPeiTxt.width) / 2;
         this._piPeiTxt.y = (this._lingQuBtn.height - this._piPeiTxt.height) / 2;
         this._lingQuBtn.addChild(this._piPeiTxt);
         this.updateBtnStats();
         this.updateView(this._sysTime,this._qianDaoDays,this._startTime,this._endTime,this._onlineTime,this._lingFinalPrize);
      }
      
      private function isQiandao(param1:int, param2:int, param3:int) : Boolean
      {
         var _loc5_:DayCell = null;
         var _loc4_:Boolean = false;
         for each(_loc5_ in this._dayCells)
         {
            if(_loc5_.dateInfo.year == param1 && _loc5_.dateInfo.month == param2 && _loc5_.dateInfo.date == param3)
            {
               _loc4_ = _loc5_.qiaoDao;
            }
         }
         return _loc4_;
      }
      
      private function getDayByDate(param1:int, param2:int, param3:int) : Number
      {
         var _loc4_:Date = new Date(param1,param2,param3);
         return _loc4_.day;
      }
      
      private function qiandao(param1:int, param2:int, param3:int) : void
      {
         var _loc4_:DayCell = null;
         for each(_loc4_ in this._dayCells)
         {
            if(_loc4_.dateInfo.year == param1 && _loc4_.dateInfo.month == param2 && _loc4_.dateInfo.date == param3)
            {
               _loc4_.setQiaoDao();
            }
         }
      }
      
      private function lingQuHandler(param1:MouseEvent) : void
      {
         if(!this.isQuanQin())
         {
            API.ui.addNotice(LangUtil.get("CHUNJIE_QIAODIAO_TIP_3"));
            return;
         }
         if(!this._lingFinalPrize)
         {
            ChunJieHuoDongManager.getInstance().requestQianDaoTenDayPrize();
         }
      }
      
      private function isQuanQin() : Boolean
      {
         var _loc1_:Boolean = false;
         var _loc2_:int = this.endDate - this.startDate + 1;
         if(this._qianDaoDays.length >= _loc2_)
         {
            _loc1_ = true;
         }
         return _loc1_;
      }
      
      private function getPreMouthDays(param1:int, param2:int) : Array
      {
         var _loc8_:DateInfo = null;
         var _loc3_:Array = [];
         var _loc4_:int = param1;
         var _loc5_:int = param2 - 1;
         if(param2 == 0)
         {
            _loc4_ = param1 - 1;
            _loc5_ = 11;
         }
         var _loc6_:int = this.getLastDay(_loc4_,_loc5_);
         var _loc7_:int = 1;
         while(_loc7_ <= _loc6_)
         {
            _loc8_ = new DateInfo();
            _loc8_.index = _loc7_;
            _loc8_.year = _loc4_;
            _loc8_.month = _loc5_;
            _loc8_.date = _loc7_;
            _loc8_.day = this.getDayByDate(_loc4_,_loc5_,_loc7_);
            _loc3_.push(_loc8_);
            _loc7_++;
         }
         _loc3_.sortOn("index",Array.NUMERIC);
         return _loc3_;
      }
      
      private function getCurMouthDays(param1:int, param2:int) : Array
      {
         var _loc6_:DateInfo = null;
         var _loc3_:Array = [];
         var _loc4_:int = this.getLastDay(param1,param2);
         var _loc5_:int = 1;
         while(_loc5_ <= _loc4_)
         {
            _loc6_ = new DateInfo();
            _loc6_.index = _loc5_;
            _loc6_.year = param1;
            _loc6_.month = param2;
            _loc6_.date = _loc5_;
            _loc6_.day = this.getDayByDate(param1,param2,_loc5_);
            _loc3_.push(_loc6_);
            _loc5_++;
         }
         _loc3_.sortOn("index",Array.NUMERIC);
         return _loc3_;
      }
      
      private function getNextMouthDays(param1:int, param2:int) : Array
      {
         var _loc8_:DateInfo = null;
         var _loc3_:Array = [];
         var _loc4_:int = param1;
         var _loc5_:int = param2 + 1;
         if(param2 == 11)
         {
            _loc4_ = param1 + 1;
            _loc5_ = 0;
         }
         var _loc6_:int = this.getLastDay(_loc4_,_loc5_);
         var _loc7_:int = 1;
         while(_loc7_ <= _loc6_)
         {
            _loc8_ = new DateInfo();
            _loc8_.index = _loc7_;
            _loc8_.year = _loc4_;
            _loc8_.month = _loc5_;
            _loc8_.date = _loc7_;
            _loc8_.day = this.getDayByDate(_loc4_,_loc5_,_loc7_);
            _loc3_.push(_loc8_);
            _loc7_++;
         }
         _loc3_.sortOn("index",Array.NUMERIC);
         return _loc3_;
      }
      
      private function getMonthIcon(param1:int) : Sprite
      {
         var _loc8_:Class = null;
         var _loc9_:Sprite = null;
         var _loc2_:Sprite = new Sprite();
         var _loc3_:String = String(param1 + 1);
         var _loc4_:Array = _loc3_.split("");
         var _loc5_:uint = 0;
         while(_loc5_ < _loc4_.length)
         {
            _loc8_ = ApplicationDomain.currentDomain.getDefinition("UISwf_OldPlayerHuiGui_" + _loc4_[_loc5_]) as Class;
            _loc9_ = new _loc8_() as Sprite;
            _loc2_.addChild(_loc9_);
            _loc9_.x = _loc5_ * _loc9_.width;
            _loc9_.y = 3;
            if(String(_loc4_[_loc5_]) != "1")
            {
               _loc9_.x -= 5;
            }
            _loc5_++;
         }
         var _loc6_:Class = ApplicationDomain.currentDomain.getDefinition("UISwf_OldPlayerHuiGui_yue") as Class;
         var _loc7_:Sprite = new _loc6_() as Sprite;
         _loc2_.addChild(_loc7_);
         if(_loc4_.length > 1)
         {
            _loc7_.x = 2 * _loc9_.width - 6;
         }
         else
         {
            _loc7_.x = _loc9_.width - 6;
         }
         return _loc2_;
      }
      
      private function getStartDayIndex(param1:Array) : int
      {
         var _loc4_:DateInfo = null;
         var _loc2_:int = -1;
         var _loc3_:int = 0;
         while(_loc3_ < param1.length)
         {
            _loc4_ = param1[_loc3_];
            if(_loc4_.year == this.startYear && _loc4_.date == this.startDate && _loc4_.month == this.startMonth)
            {
               _loc2_ = _loc3_;
               break;
            }
            _loc3_++;
         }
         return _loc2_;
      }
      
      private function showItemView(param1:Array) : void
      {
         var _loc3_:PrizeItemInfo = null;
         var _loc4_:ItemData = null;
         var _loc5_:PrizeItemCell = null;
         var _loc2_:uint = 0;
         while(_loc2_ < param1.length)
         {
            _loc3_ = param1[_loc2_];
            _loc4_ = ItemFactory.createSingleItem(_loc3_.itemid);
            _loc4_.count = _loc3_.count;
            _loc4_.canTrade = false;
            _loc5_ = new PrizeItemCell();
            _loc5_.x = this._dateBg.x + (_loc5_.width + 5) * _loc2_;
            _loc5_.y = this._prizeDesc.y + this._prizeDesc.height;
            _loc5_.setCellValue(_loc4_);
            addChild(_loc5_);
            _loc5_.setPic();
            this._itemCells.push(_loc5_);
            _loc2_++;
         }
      }
      
      private function getLastDay(param1:int, param2:int) : int
      {
         var _loc3_:Array = new Array(31,28,31,30,31,30,31,31,30,31,30,31);
         if(param1 % 4 == 0 && param1 % 100 != 0 || param1 % 400 == 0)
         {
            _loc3_[1] = 29;
         }
         return _loc3_[param2];
      }
      
      public function destroy() : void
      {
         var _loc1_:PrizeItemCell = null;
         var _loc2_:DayCell = null;
         this._passTime.stop();
         this._qianDaoBtn.removeEventListener(MouseEvent.CLICK,this.qianDaoHandler);
         this._lingQuBtn.removeEventListener(MouseEvent.CLICK,this.lingQuHandler);
         for each(_loc1_ in this._itemCells)
         {
            _loc1_.removeData();
         }
         for each(_loc2_ in this._dayCells)
         {
            _loc2_.destroy();
         }
         while(this.numChildren > 0)
         {
            removeChildAt(0);
         }
      }
      
      private function qianDaoHandler(param1:MouseEvent) : void
      {
         if(this._passTime.passTime > 0)
         {
            API.ui.addNotice(LangUtil.get("CHUNJIE_QIAODIAO_TIP_1"));
            return;
         }
         if(this.isQiandao(this._date.fullYear,this._date.month,this._date.date))
         {
            API.ui.addNotice(LangUtil.get("CHUNJIE_QIAODIAO_TIP_2"));
            return;
         }
         ChunJieHuoDongManager.getInstance().requestQianDaoOneDayPrize();
      }
   }
}

