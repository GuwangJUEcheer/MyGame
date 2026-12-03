package com.mxw.uifl.controls.kuafu
{
   import com.mxw.common.API;
   import com.mxw.common.ImgUtil;
   import com.mxw.common.gameCommon.language.CN;
   import com.mxw.common.tools.ImgType;
   import com.mxw.common.tools.LangUtil;
   import com.mxw.common.ui.UIConfig;
   import com.mxw.data.war.PlayerEndStatics;
   import com.mxw.data.war.War3V3EndStatics;
   import com.mxw.uifl.base.controls.MButton3;
   import com.mxw.uifl.base.controls.MGlowLabel;
   import com.mxw.uifl.base.controls.MLabel;
   import com.mxw.uifl.base.controls.MTextInput2;
   import com.mxw.uifl.base.controls.TextArea2;
   import com.mxw.uifl.base.controls.UIWindow;
   import com.mxw.uifl.base.utils.BaseUtil;
   import fl.controls.List;
   import fl.data.DataProvider;
   import flash.display.DisplayObject;
   import flash.events.MouseEvent;
   import flash.geom.Point;
   
   public class KuaFuJingJiResultWindow extends UIWindow
   {
      
      private var _infoFiled:TextArea2;
      
      private var _list:List;
      
      private var _data:War3V3EndStatics;
      
      private var _gainFiled:TextArea2;
      
      private var _lanDuiFlag:MTextInput2;
      
      private var _huangDuiFlag:MTextInput2;
      
      private var _exitBtn:MButton3;
      
      public function KuaFuJingJiResultWindow()
      {
         super(570,320,true);
      }
      
      public function test() : void
      {
         this._huangDuiFlag.text = 10 + "";
         this._lanDuiFlag.text = 10 + "";
         var _loc1_:int = 10;
         var _loc2_:int = 10;
         if(_loc1_ > _loc2_)
         {
            this._infoFiled.text = LangUtil.get("KUAFU_JINGJI_RESULT_SUCCESS");
         }
         else if(_loc1_ < _loc2_)
         {
            this._infoFiled.text = LangUtil.get("KUAFU_JINGJI_RESULT_FAIL");
         }
         else
         {
            this._infoFiled.text = LangUtil.get("KUAFU_JINGJI_RESULT_PINGJU");
         }
         var _loc3_:String = CN.replaceString(LangUtil.get("KUAFU3V3_SHOUYI_INFO"),100,1000,100000);
         var _loc4_:String = CN.replaceString(LangUtil.get("KUAFU3V3_SHOUYI_INFO"),100,1000,100000);
         var _loc5_:String = CN.replaceString(LangUtil.get("KUAFU3V3_SHOUYI_INFO"),100,1000,100000);
         this._gainFiled.text = CN.replaceString(LangUtil.get("KUAFU_JINGJI_SHOUYI"),_loc3_,_loc4_,_loc5_);
      }
      
      public function setData(param1:War3V3EndStatics) : void
      {
         var _loc2_:PlayerEndStatics = null;
         var _loc3_:Object = null;
         var _loc4_:String = null;
         var _loc5_:String = null;
         var _loc6_:String = null;
         var _loc7_:int = 0;
         if(param1)
         {
            this._data = param1;
            if(this._data.arr)
            {
               this._data.arr.sort(this.sortData);
               this._list.dataProvider = new DataProvider(this._data.arr);
               _loc7_ = 0;
               while(_loc7_ < this._data.arr.length)
               {
                  if(this._data.arr[_loc7_].playerId == API.dataCenter.stats.id)
                  {
                     _loc2_ = this._data.arr[_loc7_];
                     break;
                  }
                  _loc7_++;
               }
            }
            this._huangDuiFlag.text = this._data.yellowFlagCnt + "";
            this._lanDuiFlag.text = this._data.blueFlagCnt + "";
            if(this._data.result == 0)
            {
               this._infoFiled.text = LangUtil.get("KUAFU_JINGJI_RESULT_PINGJU");
            }
            else if(this._data.result == 1 && KuaFuManager.getInstance().team == KuaFuManager.YELLOW_TEAM || this._data.result == 2 && KuaFuManager.getInstance().team == KuaFuManager.BLUE_TEAM)
            {
               this._infoFiled.text = LangUtil.get("KUAFU_JINGJI_RESULT_SUCCESS");
            }
            else
            {
               this._infoFiled.text = LangUtil.get("KUAFU_JINGJI_RESULT_FAIL");
            }
            _loc3_ = ImgUtil.getImg(ImgType.War3V3,"gain");
            _loc4_ = CN.replaceString(LangUtil.get("KUAFU3V3_SHOUYI_INFO"),_loc2_.thisMatchExp,_loc2_.todayExp,_loc3_.maxExp);
            _loc5_ = CN.replaceString(LangUtil.get("KUAFU3V3_SHOUYI_INFO"),_loc2_.thisMatchZq,_loc2_.todayZq,_loc3_.maxZq);
            _loc6_ = CN.replaceString(LangUtil.get("KUAFU3V3_SHOUYI_INFO"),_loc2_.thisMatchFame,_loc2_.todayFame,_loc3_.maxFame);
            this._gainFiled.text = CN.replaceString(LangUtil.get("KUAFU_JINGJI_SHOUYI"),_loc4_,_loc5_,_loc6_);
         }
      }
      
      override protected function createChildren() : void
      {
         var _loc1_:Point = null;
         var _loc4_:DisplayObject = null;
         var _loc5_:DisplayObject = null;
         super.createChildren();
         title = LangUtil.get("KUAFU_JINGJI_RESULT_TITLE");
         this._list = new List();
         this._list.x = _contentBg.x + UIConfig.BORDER_GAP;
         this._list.y = _contentBg.y + 24;
         this._list.width = _contentBg.width - UIConfig.BORDER_GAP * 2;
         this._list.height = 126;
         this._list.rowHeight = 21;
         this._list.setStyle("cellRenderer",KuaFuJingJiResultCell);
         addChild(this._list);
         _loc1_ = new Point();
         _loc1_.x = _contentBg.x;
         _loc1_.y = _contentBg.y + 4;
         var _loc2_:Number = 60;
         var _loc3_:Array = LangUtil.get("KUAFU_JINGJI_LIST_NAMES").split(",");
         this.createListLable(_loc3_[0],_loc1_,_loc2_);
         _loc1_.x += _loc2_;
         _loc2_ = 80;
         this.createListLable(_loc3_[1],_loc1_,_loc2_);
         _loc1_.x += _loc2_;
         _loc2_ = 80;
         this.createListLable(_loc3_[2],_loc1_,_loc2_);
         _loc1_.x += _loc2_;
         _loc2_ = 80;
         this.createListLable(_loc3_[3],_loc1_,_loc2_);
         _loc1_.x += _loc2_;
         _loc2_ = 80;
         this.createListLable(_loc3_[4],_loc1_,_loc2_);
         _loc1_.x += _loc2_;
         _loc2_ = 80;
         this.createListLable(_loc3_[5],_loc1_,_loc2_);
         _loc1_.x += _loc2_;
         _loc2_ = 80;
         this.createListLable(_loc3_[6],_loc1_,_loc2_,false);
         _loc4_ = new LineHPicF();
         _loc4_.width = this._list.width;
         _loc4_.x = this._list.x;
         _loc4_.y = _loc1_.y + 18;
         addChild(_loc4_);
         _loc5_ = new MPane_background();
         _loc5_.width = 100;
         _loc5_.height = 91;
         _loc5_.x = this._list.x;
         _loc5_.y = this._list.y + this._list.height + UIConfig.BORDER_GAP;
         addChild(_loc5_);
         var _loc6_:MLabel = BaseUtil.getLabel(LangUtil.get("KUAFU_JINGJI_HUANGDUI"),UIConfig.UI_YELLOW);
         _loc6_.setPosition(_loc5_.x + 4,_loc5_.y + 2);
         addChild(_loc6_);
         this._huangDuiFlag = new MTextInput2();
         this._huangDuiFlag.width = 85;
         this._huangDuiFlag.color = UIConfig.UI_YELLOW;
         this._huangDuiFlag.x = _loc6_.x;
         this._huangDuiFlag.y = _loc6_.y + 20;
         addChild(this._huangDuiFlag);
         var _loc7_:MLabel = BaseUtil.getLabel(LangUtil.get("KUAFU_JINGJI_LANDUI"),UIConfig.UI_BLUE);
         _loc7_.setPosition(_loc6_.x,this._huangDuiFlag.y + 20);
         addChild(_loc7_);
         this._lanDuiFlag = new MTextInput2();
         this._lanDuiFlag.width = 85;
         this._lanDuiFlag.color = UIConfig.UI_BLUE;
         this._lanDuiFlag.x = _loc6_.x;
         this._lanDuiFlag.y = _loc7_.y + 20;
         addChild(this._lanDuiFlag);
         var _loc8_:DisplayObject = new MPane_background();
         _loc8_.width = _contentBg.width - _loc5_.width - UIConfig.BORDER_GAP * 3;
         _loc8_.height = _loc5_.height;
         _loc8_.x = _loc5_.x + _loc5_.width + UIConfig.BORDER_GAP;
         _loc8_.y = _loc5_.y;
         addChild(_loc8_);
         this._infoFiled = new TextArea2();
         this._infoFiled.hasGlow = true;
         this._infoFiled.setSize(_loc8_.width - UIConfig.BORDER_GAP * 2,40);
         this._infoFiled.setPosition(_loc8_.x + UIConfig.BORDER_GAP,_loc8_.y + 1);
         addChild(this._infoFiled);
         this._gainFiled = new TextArea2();
         this._gainFiled.paddingV = 0;
         this._gainFiled.hasGlow = true;
         this._gainFiled.setSize(this._infoFiled.width - 24,50);
         this._gainFiled.setPosition(this._infoFiled.x + 24,this._infoFiled.y + this._infoFiled.height - 1);
         addChild(this._gainFiled);
         this._exitBtn = BaseUtil.getButton(LangUtil.get("KUAFU_JINGJI_EXIT_BUTTON"));
         this._exitBtn.x = (_width - this._exitBtn.width) / 2;
         this._exitBtn.y = _height - this._exitBtn.height - UIConfig.BORDER_GAP;
         addChild(this._exitBtn);
         this._exitBtn.addEventListener(MouseEvent.CLICK,this.exitHandler);
         this.test();
      }
      
      private function createListLable(param1:String, param2:Point, param3:Number, param4:Boolean = true) : void
      {
         var _loc6_:DisplayObject = null;
         var _loc5_:MGlowLabel = new MGlowLabel();
         _loc5_.adjustContent = false;
         _loc5_.color = UIConfig.UI_ZHONG_SE;
         _loc5_.align = "center";
         _loc5_.setPosition(param2.x,param2.y - 2);
         _loc5_.setSize(param3,20);
         _loc5_.text = param1;
         addChild(_loc5_);
         if(param4)
         {
            _loc6_ = new TableSeparatorLineF();
            _loc6_.x = param2.x + param3;
            _loc6_.y = param2.y;
            addChild(_loc6_);
         }
      }
      
      private function sortData(param1:PlayerEndStatics, param2:PlayerEndStatics) : int
      {
         if(param1.flagOccupated > param2.flagOccupated)
         {
            return -1;
         }
         if(param1.flagOccupated < param2.flagOccupated)
         {
            return 1;
         }
         if(param1.killCount > param2.killCount)
         {
            return -1;
         }
         if(param1.killCount < param2.killCount)
         {
            return 1;
         }
         if(param1.beKilledCount > param2.beKilledCount)
         {
            return -1;
         }
         if(param1.beKilledCount > param2.beKilledCount)
         {
            return 1;
         }
         return 0;
      }
      
      private function exitHandler(param1:MouseEvent) : void
      {
         API.client.requestLeaveWar3V3();
         onCloseBtnClick(null);
      }
   }
}

