package com.mxw.uifl.controls.spousal
{
   import com.mxw.common.tools.JobTool;
   import com.mxw.common.tools.LangUtil;
   import com.mxw.roles.avatar.PortraitHead;
   import com.mxw.uifl.base.controls.MLabel;
   import com.mxw.uifl.base.controls.MWindow;
   import com.mxw.uifl.base.utils.BaseUtil;
   import flash.display.Sprite;
   
   public class CharInfoPane extends MWindow
   {
      
      public var levelCell:MLabel;
      
      private var _data:Object;
      
      public var familyCell:MLabel;
      
      public var tishiTf:MLabel;
      
      public var nameCell:MLabel;
      
      public var charHeadBg:Sprite;
      
      public var jobCell:MLabel;
      
      public function CharInfoPane()
      {
         super();
         _isDrag = false;
         this.inti();
      }
      
      private function inti() : void
      {
         this.charHeadBg = new MGrid_background();
         this.charHeadBg.width = this.charHeadBg.height = 54;
         addChild(this.charHeadBg);
         this.nameCell = BaseUtil.getLabel("",2003199,true);
         this.setLabel(this.nameCell,this.charHeadBg.width + 10,-8,100,20);
         this.levelCell = BaseUtil.getLabel("",2003199,true);
         this.setLabel(this.levelCell,this.nameCell.x + this.nameCell.width,-8,100,20);
         this.jobCell = BaseUtil.getLabel("",2003199,true);
         this.setLabel(this.jobCell,this.nameCell.x,this.nameCell.y + this.nameCell.height + 5,100,20);
         this.familyCell = BaseUtil.getLabel("",2003199,true);
         this.setLabel(this.familyCell,this.levelCell.x,this.levelCell.y + this.levelCell.height + 5,100,20);
         this.tishiTf = BaseUtil.getLabel("",16711680,true);
         this.setLabel(this.tishiTf,this.nameCell.x,this.familyCell.y + this.familyCell.height + 5,300,20);
      }
      
      public function setData(param1:Object) : void
      {
         this._data = param1;
         this.nameCell.htmlText = "<font color=\"#1e90ff\">" + LangUtil.get("CHARACTOR_NAME") + "：" + param1.name + "</font>";
         this.levelCell.htmlText = "<font color=\"#1e90ff\">" + LangUtil.get("FAMILLY_GONGXIAN_WINDOW_LEVEL") + "：" + param1.level + "</font>";
         this.jobCell.htmlText = "<font color=\"#1e90ff\">" + LangUtil.get("CHARACTOR_JOB") + "：" + JobTool.getJobString(param1.job) + "</font>";
         this.familyCell.htmlText = "<font color=\"#1e90ff\">" + LangUtil.get("FAMILLY__WINDOW_TITLE") + "：" + param1.banghui + "</font>";
         this.setHeadIcon();
      }
      
      private function setHeadIcon() : void
      {
         var _loc1_:PortraitHead = null;
         if(this._data.face > 0)
         {
            _loc1_ = new PortraitHead(true,this.charHeadBg.width - 5,this.charHeadBg.height - 5,PortraitHead.TYPE_CHAR);
            _loc1_.skin = this._data.face;
            if(_loc1_)
            {
               _loc1_.x = this.charHeadBg.width - _loc1_.width >> 1;
               _loc1_.y = this.charHeadBg.height - _loc1_.height >> 1;
               this.charHeadBg.addChild(_loc1_);
            }
         }
      }
      
      public function isProposa(param1:Boolean) : void
      {
         if(param1)
         {
            this.tishiTf.htmlText = LangUtil.get("CHARINFO_PANE_TISHI_TEXT_1");
         }
         else
         {
            this.tishiTf.htmlText = LangUtil.get("CHARINFO_PANE_TISHI_TEXT_2");
         }
      }
      
      private function setLabel(param1:MLabel, param2:int, param3:int, param4:int = 100, param5:int = 100) : void
      {
         param1.adjustContent = false;
         param1.x = param2;
         param1.y = param3 - 2;
         param1.width = param4;
         param1.height = param5;
         addChild(param1);
      }
   }
}

